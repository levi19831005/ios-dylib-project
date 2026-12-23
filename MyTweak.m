#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>

// 示例：hook 目标 App 里的 ViewController.viewDidLoad
// 实际使用时把类名/方法名换成你用 Frida 枚举到的目标
static IMP gOrig_viewDidLoad = NULL;

static void my_viewDidLoad(id self, SEL _cmd) {
    NSLog(@"[MyTweak] viewDidLoad BEFORE self=%@", self);
    if (gOrig_viewDidLoad) {
        ((void (*)(id, SEL))gOrig_viewDidLoad)(self, _cmd);
    }
    NSLog(@"[MyTweak] viewDidLoad AFTER");
}

__attribute__((constructor)) static void tweak_init(void) {
    NSLog(@"[MyTweak] loaded into %@", [[NSBundle mainBundle] bundleIdentifier]);

    Class cls = objc_getClass("ViewController");
    if (!cls) return;

    Method m = class_getInstanceMethod(cls, @selector(viewDidLoad));
    if (!m) return;
    gOrig_viewDidLoad = method_setImplementation(m, (IMP)my_viewDidLoad);
}
