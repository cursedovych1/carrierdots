#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <notify.h>

#define PREFS_ID CFSTR("com.cursedovych1.carrierdots")
#define NOTE_PREFS "com.cursedovych1.carrierdots/prefs"   // Настройки -> SpringBoard
#define NOTE_STATE "com.cursedovych1.carrierdots/state"   // SpringBoard -> все процессы

static BOOL gEnabled = YES;
static BOOL gShowEmpty = YES;
static NSInteger kDotCount = 5;
static CGFloat kDotSize = 5.5;
static CGFloat kDotGap = 1.0;
static CGFloat kRingWidth = 0.75;

@interface _UIStatusBarCellularSignalView : UIView
@property (nonatomic) NSInteger numberOfBars;
@property (nonatomic) NSInteger numberOfActiveBars;
@property (nonatomic, copy) UIColor *activeColor;
- (void)cd_redraw;
@end

static char kContainerKey;
static NSHashTable *gViews;

static CGFloat CDWidth(void) {
    return kDotCount * kDotSize + (kDotCount - 1) * kDotGap;
}

// Приложения в песочнице не могут надёжно читать настройки твика,
// поэтому SpringBoard упаковывает их в одно число и раздаёт через notify state.
static double CDPref(CFStringRef key, double fallback) {
    id value = CFBridgingRelease(CFPreferencesCopyAppValue(key, PREFS_ID));
    return value ? [value doubleValue] : fallback;
}

static void CDPublish(void) {
    CFPreferencesAppSynchronize(PREFS_ID);
    uint64_t s = 1;
    s |= (uint64_t)(CDPref(CFSTR("enabled"), 1) != 0) << 1;
    s |= (uint64_t)(CDPref(CFSTR("showEmpty"), 1) != 0) << 2;
    s |= (uint64_t)lround(CDPref(CFSTR("dotCount"), 5)) << 8;
    s |= (uint64_t)lround(CDPref(CFSTR("dotSize"), 5.5) * 10) << 16;
    s |= (uint64_t)lround(CDPref(CFSTR("dotGap"), 1.0) * 10) << 24;
    s |= (uint64_t)lround(CDPref(CFSTR("ringWidth"), 0.75) * 100) << 32;

    static int token = 0;
    if (!token) notify_register_check(NOTE_STATE, &token);
    notify_set_state(token, s);
    notify_post(NOTE_STATE);
}

static void CDLoad(void) {
    static int token = 0;
    if (!token) notify_register_check(NOTE_STATE, &token);
    uint64_t s = 0;
    notify_get_state(token, &s);
    if (!(s & 1)) return; // ещё не опубликовано, остаются значения по умолчанию
    gEnabled = (s >> 1) & 1;
    gShowEmpty = (s >> 2) & 1;
    kDotCount = (s >> 8) & 0xFF;
    kDotSize = ((s >> 16) & 0xFF) / 10.0;
    kDotGap = ((s >> 24) & 0xFF) / 10.0;
    kRingWidth = ((s >> 32) & 0xFF) / 100.0;
}

%hook _UIStatusBarCellularSignalView

%new
- (void)cd_redraw {
    CALayer *container = objc_getAssociatedObject(self, &kContainerKey);
    if (!container) {
        container = [CALayer layer];
        [container addSublayer:[CAShapeLayer layer]]; // заполненные точки
        [container addSublayer:[CAShapeLayer layer]]; // пустые кружки
        objc_setAssociatedObject(self, &kContainerKey, container, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (!gEnabled) {
        if (container.superlayer) {
            [container removeFromSuperlayer];
            for (CALayer *layer in self.layer.sublayers) layer.hidden = NO;
        }
        return;
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    if (container.superlayer != self.layer) [self.layer addSublayer:container];

    // прячем стандартные полоски
    for (CALayer *layer in self.layer.sublayers) {
        if (layer != container) layer.hidden = YES;
    }

    // iOS 15 даёт 0..4 деления, переводим в 0..kDotCount
    NSInteger total = MAX(self.numberOfBars, 1);
    NSInteger active = lround((double)self.numberOfActiveBars * kDotCount / total);

    UIBezierPath *filled = [UIBezierPath bezierPath];
    UIBezierPath *rings = [UIBezierPath bezierPath];
    CGFloat y = (self.bounds.size.height - kDotSize) / 2.0;

    for (NSInteger i = 0; i < kDotCount; i++) {
        CGRect r = CGRectMake(i * (kDotSize + kDotGap), y, kDotSize, kDotSize);
        if (i < active) {
            [filled appendPath:[UIBezierPath bezierPathWithOvalInRect:r]];
        } else if (gShowEmpty) {
            CGRect inner = CGRectInset(r, kRingWidth / 2.0, kRingWidth / 2.0);
            [rings appendPath:[UIBezierPath bezierPathWithOvalInRect:inner]];
        }
    }

    UIColor *color = self.activeColor ?: self.tintColor;
    CAShapeLayer *filledLayer = (CAShapeLayer *)container.sublayers[0];
    CAShapeLayer *ringLayer = (CAShapeLayer *)container.sublayers[1];

    filledLayer.path = filled.CGPath;
    filledLayer.fillColor = color.CGColor;

    ringLayer.path = rings.CGPath;
    ringLayer.fillColor = [UIColor clearColor].CGColor;
    ringLayer.strokeColor = color.CGColor;
    ringLayer.lineWidth = kRingWidth;

    [CATransaction commit];
}

// расширяем место под индикатор, чтобы точки не наезжали на имя оператора
- (CGSize)intrinsicContentSize {
    CGSize size = %orig;
    if (gEnabled) size.width = CDWidth();
    return size;
}

- (CGSize)sizeThatFits:(CGSize)fits {
    CGSize size = %orig;
    if (gEnabled) size.width = CDWidth();
    return size;
}

- (void)layoutSubviews {
    %orig;
    [self cd_redraw];
}

- (void)didMoveToWindow {
    %orig;
    [gViews addObject:self];
    [self invalidateIntrinsicContentSize];
    [self setNeedsLayout];
}

- (void)setNumberOfActiveBars:(NSInteger)value {
    %orig;
    [self setNeedsLayout];
}

- (void)setActiveColor:(UIColor *)color {
    %orig;
    [self setNeedsLayout];
}

%end

%ctor {
    @autoreleasepool {
        gViews = [NSHashTable weakObjectsHashTable];

        if ([[NSBundle mainBundle].bundleIdentifier isEqualToString:@"com.apple.springboard"]) {
            int prefsToken;
            notify_register_dispatch(NOTE_PREFS, &prefsToken, dispatch_get_main_queue(), ^(int x) {
                CDPublish();
            });
            CDPublish();

            // кнопка "Респринг" в настройках: SpringBoard завершается и запускается заново
            int respringToken;
            notify_register_dispatch("com.cursedovych1.carrierdots/respring", &respringToken, dispatch_get_main_queue(), ^(int x) {
                exit(0);
            });
        }

        CDLoad();
        int stateToken;
        notify_register_dispatch(NOTE_STATE, &stateToken, dispatch_get_main_queue(), ^(int x) {
            CDLoad();
            for (UIView *view in gViews.allObjects) {
                [view invalidateIntrinsicContentSize];
                [view setNeedsLayout];
                [view.superview setNeedsLayout];
            }
        });

        %init;
    }
}
