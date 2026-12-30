#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <stdint.h>

NS_ASSUME_NONNULL_BEGIN

extern uint64_t g_kernel_base;
extern uint64_t g_kernel_slide;

FOUNDATION_EXPORT NSNotificationName const ProbeLogDidChangeNotification;

void probe_log_init(void);
void log_user(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
NSString *probe_log_snapshot(void);
NSString * _Nullable probe_log_file_path(void);

NS_ASSUME_NONNULL_END
