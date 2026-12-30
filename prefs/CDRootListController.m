#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#import <notify.h>

#define CD_ID @"com.cursedovych1.carrierdots"
#define CD_NOTE @"com.cursedovych1.carrierdots/prefs"
#define CD_RESPRING "com.cursedovych1.carrierdots/respring"

@interface PSSpecifier (CD)
- (void)setValues:(NSArray *)values titles:(NSArray *)titles;
@end

@interface CDRootListController : PSListController
@end

@implementation CDRootListController

- (BOOL)isEnglish {
    CFPreferencesAppSynchronize((__bridge CFStringRef)CD_ID);
    id value = CFBridgingRelease(CFPreferencesCopyAppValue(CFSTR("lang"), (__bridge CFStringRef)CD_ID));
    return [value integerValue] == 1;
}

- (NSString *)ru:(NSString *)ru en:(NSString *)en {
    return [self isEnglish] ? en : ru;
}

- (PSSpecifier *)itemNamed:(NSString *)name cell:(PSCellType)cell key:(NSString *)key value:(id)value {
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name
                                                    target:self
                                                       set:@selector(setPreferenceValue:specifier:)
                                                       get:@selector(readPreferenceValue:)
                                                    detail:Nil
                                                      cell:cell
                                                      edit:Nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:value forKey:@"default"];
    [s setProperty:CD_ID forKey:@"defaults"];
    [s setProperty:CD_NOTE forKey:@"PostNotification"];
    return s;
}

- (NSArray *)sliderNamed:(NSString *)name key:(NSString *)key value:(double)value min:(double)min max:(double)max {
    PSSpecifier *s = [self itemNamed:nil cell:PSSliderCell key:key value:@(value)];
    [s setProperty:@(min) forKey:@"min"];
    [s setProperty:@(max) forKey:@"max"];
    [s setProperty:@YES forKey:@"showValue"];
    return @[[PSSpecifier groupSpecifierWithName:name], s];
}

- (NSArray *)specifiers {
    if (_specifiers) return _specifiers;
    NSMutableArray *list = [NSMutableArray array];

    [list addObject:[PSSpecifier groupSpecifierWithName:[self ru:@"Язык" en:@"Language"]]];
    PSSpecifier *lang = [self itemNamed:nil cell:PSSegmentCell key:@"lang" value:@0];
    [lang setValues:@[@0, @1] titles:@[@"Русский", @"English"]];
    [list addObject:lang];

    [list addObject:[PSSpecifier groupSpecifierWithName:@"Carrierdots"]];
    [list addObject:[self itemNamed:[self ru:@"Включить" en:@"Enabled"] cell:PSSwitchCell key:@"enabled" value:@YES]];
    [list addObject:[self itemNamed:[self ru:@"Пустые кружки" en:@"Empty circles"] cell:PSSwitchCell key:@"showEmpty" value:@YES]];

    [list addObject:[PSSpecifier groupSpecifierWithName:[self ru:@"Количество точек" en:@"Number of dots"]]];
    PSSpecifier *count = [self itemNamed:nil cell:PSSegmentCell key:@"dotCount" value:@5];
    [count setValues:@[@4, @5] titles:@[@"4", @"5"]];
    [list addObject:count];

    [list addObjectsFromArray:[self sliderNamed:[self ru:@"Размер точки" en:@"Dot size"] key:@"dotSize" value:5.5 min:3 max:7]];
    [list addObjectsFromArray:[self sliderNamed:[self ru:@"Расстояние между точками" en:@"Dot spacing"] key:@"dotGap" value:1.0 min:0.5 max:3]];
    [list addObjectsFromArray:[self sliderNamed:[self ru:@"Толщина контура" en:@"Outline width"] key:@"ringWidth" value:0.75 min:0.5 max:1.5]];

    PSSpecifier *group = [PSSpecifier emptyGroupSpecifier];
    [group setProperty:[self ru:@"Если точки стоят криво, сделайте респринг." en:@"If the dots look misaligned, respring."] forKey:@"footerText"];
    [list addObject:group];
    PSSpecifier *button = [PSSpecifier preferenceSpecifierNamed:[self ru:@"Респринг" en:@"Respring"]
                                                         target:self set:NULL get:NULL detail:Nil cell:PSButtonCell edit:Nil];
    button->action = @selector(respring);
    [list addObject:button];

    _specifiers = [list copy];
    return _specifiers;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    [super setPreferenceValue:value specifier:specifier];
    if ([[specifier propertyForKey:@"key"] isEqualToString:@"lang"]) {
        // перерисовываем меню на новом языке после того, как переключатель отработал
        dispatch_async(dispatch_get_main_queue(), ^{ [self reloadSpecifiers]; });
    }
}

- (void)respring {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:[self ru:@"Сделать респринг?" en:@"Respring now?"]
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:[self ru:@"Отмена" en:@"Cancel"] style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:[self ru:@"Да" en:@"Yes"] style:UIAlertActionStyleDestructive handler:^(UIAlertAction *a) {
        notify_post(CD_RESPRING);
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
