#import "FloraAppListViewController.h"

@interface LSApplicationProxy : NSObject
@property (nonatomic, readonly) NSString *applicationType;
@property (nonatomic, readonly) NSString *applicationIdentifier;
@property (nonatomic, readonly) NSString *localizedName;
@end

@interface LSApplicationWorkspace : NSObject
+ (id)defaultWorkspace;
- (NSArray *)allInstalledApplications;
@end

@interface UIImage (Private)
+ (UIImage *)_applicationIconImageForBundleIdentifier:(NSString *)bundleIdentifier format:(int)format scale:(CGFloat)scale;
@end

@implementation FloraAppListViewController

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *specifiers = [NSMutableArray array];
        
        NSArray *apps = [[NSClassFromString(@"LSApplicationWorkspace") defaultWorkspace] allInstalledApplications];
        
        NSArray *sortedApps = [apps sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
            NSString *name1 = [obj1 localizedName] ?: @"";
            NSString *name2 = [obj2 localizedName] ?: @"";
            return [name1 localizedCaseInsensitiveCompare:name2];
        }];
        
        PSSpecifier *groupSpecifier = [PSSpecifier groupSpecifierWithName:@"Applications"];
        [specifiers addObject:groupSpecifier];
        
        for (id app in sortedApps) {
            NSString *bundleId = [app applicationIdentifier];
            NSString *name = [app localizedName];
            
            if (!bundleId || !name || [name length] == 0 || [bundleId containsString:@"com.apple.subsystem"] || [bundleId containsString:@"com.apple.WebKit"]) {
                continue;
            }
            
            PSSpecifier *specifier = [PSSpecifier preferenceSpecifierNamed:name
                                                                    target:self
                                                                       set:@selector(setPreferenceValue:specifier:)
                                                                       get:@selector(readPreferenceValue:)
                                                                    detail:nil
                                                                      cell:PSSwitchCell
                                                                      edit:nil];
            [specifier setProperty:bundleId forKey:@"key"];
            [specifier setProperty:BUNDLE_ID forKey:@"defaults"];
            
            UIImage *icon = nil;
            if ([UIImage respondsToSelector:@selector(_applicationIconImageForBundleIdentifier:format:scale:)]) {
                icon = [UIImage _applicationIconImageForBundleIdentifier:bundleId format:0 scale:[UIScreen mainScreen].scale];
            }
            if (icon) {
                [specifier setProperty:icon forKey:@"iconImage"];
            }
            
            [specifiers addObject:specifier];
        }
        
        _specifiers = specifiers;
    }
    return _specifiers;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *bundleId = [specifier propertyForKey:@"key"];
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:BUNDLE_ID];
    NSDictionary *disabledApps = [defaults objectForKey:@"disabledApps"];
    return @([disabledApps[bundleId] boolValue]);
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *bundleId = [specifier propertyForKey:@"key"];
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:BUNDLE_ID];
    NSMutableDictionary *disabledApps = [[defaults objectForKey:@"disabledApps"] mutableCopy] ?: [NSMutableDictionary dictionary];
    
    if ([value boolValue]) {
        disabledApps[bundleId] = @YES;
    } else {
        [disabledApps removeObjectForKey:bundleId];
    }
    
    [defaults setObject:disabledApps forKey:@"disabledApps"];
    [defaults synchronize];
    
    self.selectionChanged = YES;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.selectionChanged) {
        [self promptToRespring];
    }
}

- (void)promptToRespring {
    UIAlertController *respringAlert = [Utilities alertWithDescription:@"Blacklisted apps changed. Are you sure you want to respring to apply changes?" handler:^{
        [Utilities respring];
    }];
    [self presentViewController:respringAlert animated:YES completion:nil];
}

@end
