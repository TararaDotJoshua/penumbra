#import "probe_log.h"
#import <pthread.h>
#import <stdio.h>
#import <stdarg.h>
#import <string.h>
#import <fcntl.h>
#import <unistd.h>

uint64_t g_kernel_base = 0;
uint64_t g_kernel_slide = 0;

NSNotificationName const ProbeLogDidChangeNotification = @"ProbeLogDidChangeNotification";

static NSMutableString *gLogBuffer = nil;
static NSString *gLogPath = nil;
static int gLogFd = -1;
static pthread_mutex_t gLogLock = PTHREAD_MUTEX_INITIALIZER;

void probe_log_init(void) {
    pthread_mutex_lock(&gLogLock);
    if (!gLogBuffer) {
        gLogBuffer = [NSMutableString new];
    }
    if (gLogFd < 0) {
        NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
        if (docs.length) {
            [[NSFileManager defaultManager] createDirectoryAtPath:docs
                                      withIntermediateDirectories:YES
                                                       attributes:nil
                                                            error:nil];
            gLogPath = [docs stringByAppendingPathComponent:@"probe.log"];
            gLogFd = open(gLogPath.fileSystemRepresentation, O_WRONLY | O_CREAT | O_APPEND, 0644);
        }
    }
    pthread_mutex_unlock(&gLogLock);
}

void log_user(const char *fmt, ...) {
    if (gLogFd < 0 && gLogBuffer == nil) {
        probe_log_init();
    }

    char message[4096];
    va_list ap;
    va_start(ap, fmt);
    vsnprintf(message, sizeof(message), fmt, ap);
    va_end(ap);

    fputs(message, stderr);

    pthread_mutex_lock(&gLogLock);
    if (!gLogBuffer) {
        gLogBuffer = [NSMutableString new];
    }
    [gLogBuffer appendFormat:@"%s", message];
    if (gLogFd >= 0) {
        size_t len = strlen(message);
        ssize_t written = write(gLogFd, message, len);
        (void)written;
    }
    pthread_mutex_unlock(&gLogLock);

    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:ProbeLogDidChangeNotification object:nil];
    });
}

NSString *probe_log_snapshot(void) {
    pthread_mutex_lock(&gLogLock);
    NSString *copy = gLogBuffer ? [gLogBuffer copy] : @"";
    pthread_mutex_unlock(&gLogLock);
    return copy;
}

NSString * _Nullable probe_log_file_path(void) {
    pthread_mutex_lock(&gLogLock);
    NSString *path = gLogPath;
    pthread_mutex_unlock(&gLogLock);
    return path;
}
