#import "FloraColorListController.h"

@implementation FloraColorListController

- (instancetype)init {
    self = [super init];

    if (self) {
		[self initNavigationButtons];
    }

    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    UISearchController *searchController = [[UISearchController alloc] initWithSearchResultsController:nil];
    searchController.definesPresentationContext = YES;
    searchController.hidesNavigationBarDuringPresentation = YES;
    searchController.searchBar.delegate = self;
    searchController.obscuresBackgroundDuringPresentation = NO;

    [((FloraColorListController *)self).navigationItem setSearchController:searchController];
    [((FloraColorListController *)self).navigationItem setHidesSearchBarWhenScrolling:YES];
    [self setLastSearchBarTextLength:0];
}

- (void)searchBarTextDidBeginEditing:(UISearchBar *)searchBar {
    [searchBar setShowsCancelButton:YES animated:YES];
}

- (void)searchBarTextDidEndEditing:(UISearchBar *)searchBar {
    [searchBar setShowsCancelButton:NO animated:YES];
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)text {
    if ([text length] < [self lastSearchBarTextLength]) {
        [self reloadSpecifiers];
    }

    if ([text length] > 0) {
        NSMutableArray *specifiersToKeep = [NSMutableArray array];
        
        for (PSSpecifier *specifier in [self valueForKey:@"_specifiers"]) {
            if ([specifier.name length] > 0 && [[specifier.name lowercaseString] containsString:[text lowercaseString]]) {
                [specifiersToKeep addObject:specifier];
            }
        }

        [self setSpecifiers:specifiersToKeep];
        [self reload];
    }

    [self setLastSearchBarTextLength:[text length]];
}

- (void)searchBarCancelButtonClicked:(UISearchBar *)searchBar {
    [self reloadSpecifiers];
    [self setLastSearchBarTextLength:0];
}

- (void)initNavigationButtons {
    UIButton *resetButton = [UIButton buttonWithType:UIButtonTypeCustom];
    resetButton.frame = CGRectMake(0, 0, 21, 24);
    [resetButton setImage:[[UIImage systemImageNamed:@"trash"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    resetButton.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;
    resetButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentFill;
    [resetButton addTarget:self action:@selector(promptToResetColors) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *resetButtonItem = [[UIBarButtonItem alloc] initWithCustomView:resetButton];

    UIButton *respringButton = [UIButton buttonWithType:UIButtonTypeCustom];
    respringButton.frame = CGRectMake(0, 0, 21, 24);
    [respringButton setImage:[[UIImage systemImageNamed:@"arrow.counterclockwise"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    respringButton.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;
    respringButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentFill;
    [respringButton addTarget:self action:@selector(promptToRespring) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *respringButtonItem = [[UIBarButtonItem alloc] initWithCustomView:respringButton];

    self.navigationItem.rightBarButtonItems = @[respringButtonItem, resetButtonItem];
}

- (void)promptToRespring {
    UIAlertController *respringAlert = [Utilities alertWithDescription:@"Are you sure you want to respring?" handler:^{
        [Utilities respring];
    }];

	[self presentViewController:respringAlert animated:YES completion:nil];
}

- (void)promptToResetColors {
    UIAlertController *resetColorsAlert = [Utilities alertWithDescription:@"Are you sure you want to reset all colors in this list to default?" handler:^{
        [self resetColors];
    }];

    [self presentViewController:resetColorsAlert animated:YES completion:nil];
}

- (void)resetColors {
    NSUserDefaults *userDefaults = [[NSUserDefaults alloc] initWithSuiteName:BUNDLE_ID];
    NSArray *allSpecifiers = [self specifiers];
    BOOL modified = NO;
    for (PSSpecifier *specifier in allSpecifiers) {
        NSString *key = [specifier propertyForKey:@"key"];
        if (key) {
            [userDefaults removeObjectForKey:key];
            modified = YES;
        }
    }
    if (modified) {
        [userDefaults synchronize];
        [self reloadSpecifiers];
    }
    UIAlertController *successAlert = [Utilities alertWithDescription:@"Successfully reset colors in this list! (≧◡≦)"];
    [self presentViewController:successAlert animated:YES completion:nil];
}

- (UIContextMenuConfiguration *)tableView:(UITableView *)tableView contextMenuConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath point:(CGPoint)point {
    PSSpecifier *specifier = [self specifierAtIndexPath:indexPath];
    if (!specifier) return nil;

    NSString *key = [specifier propertyForKey:@"key"];
    NSString *defaults = [specifier propertyForKey:@"defaults"];
    id cellClass = [specifier propertyForKey:@"cellClass"];

    BOOL isColorCell = NO;
    if (cellClass) {
        if ([cellClass isKindOfClass:[NSString class]]) {
            isColorCell = [cellClass isEqualToString:@"GcColorPickerCell"];
        } else {
            isColorCell = (cellClass == NSClassFromString(@"GcColorPickerCell") || [cellClass isSubclassOfClass:NSClassFromString(@"GcColorPickerCell")]);
        }
    }

    if (!isColorCell || !key || !defaults) return nil;

    NSUserDefaults *userDefaults = [[NSUserDefaults alloc] initWithSuiteName:defaults];
    if (![userDefaults objectForKey:key]) {
        return nil;
    }

    return [UIContextMenuConfiguration configurationWithIdentifier:nil previewProvider:nil actionProvider:^UIMenu * _Nullable(NSArray<UIMenuElement *> * _Nonnull suggestedActions) {
        UIAction *resetAction = [UIAction actionWithTitle:@"Reset to Default"
                                                    image:[UIImage systemImageNamed:@"trash"]
                                               identifier:nil
                                                  handler:^(__kindof UIAction * _Nonnull action) {
            [userDefaults removeObjectForKey:key];
            [userDefaults synchronize];
            [self reloadSpecifier:specifier];
        }];
        resetAction.attributes = UIMenuElementAttributesDestructive;
        return [UIMenu menuWithTitle:@"" children:@[resetAction]];
    }];
}

- (PSSpecifier *)generateSpecifierWithName:(NSString *)name parsedName:(NSString *)parsedName hexColor:(NSString *)hexColor {
    PSSpecifier *specifier = [PSSpecifier preferenceSpecifierNamed:parsedName
                                                            target:self
                                                                set:@selector(setPreferenceValue:specifier:)
                                                                get:@selector(readPreferenceValue:)
                                                             detail:nil
                                                               cell:PSLinkCell
                                                               edit:nil];

    UIImage *originalImage = [UIImage systemImageNamed:@"paintpalette.fill"];
    UIImageSymbolConfiguration *symbolConfiguration = [UIImageSymbolConfiguration configurationWithScale:UIImageSymbolScaleSmall];
    UIImage *paletteImage = [originalImage imageByApplyingSymbolConfiguration:symbolConfiguration];

    [specifier setProperty:[GcColorPickerCell class] forKey:@"cellClass"];
    [specifier setProperty:hexColor forKey:@"fallback"];
    [specifier setProperty:@1 forKey:@"style"];
    [specifier setProperty:parsedName forKey:@"label"];
    [specifier setProperty:BUNDLE_ID forKey:@"defaults"];
    [specifier setProperty:paletteImage forKey:@"iconImage"];
    [specifier setProperty:name forKey:@"key"];

    return specifier;
}

- (NSString *)parseName:(NSString *)name {
    NSString *nameWithoutColor = [name stringByReplacingOccurrencesOfString:@"Color" withString:@""];
    NSString *nameWithBackground = [nameWithoutColor stringByReplacingOccurrencesOfString:@"Bg" withString:@"Background"];

    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"([a-z])([A-Z])" options:0 error:nil];
    NSString *stringSplitIntoSpaces = [regex stringByReplacingMatchesInString:nameWithBackground
                                                           options:0
                                                             range:NSMakeRange(0, [nameWithBackground length])
                                                      withTemplate:@"$1 $2"];

    return stringSplitIntoSpaces;
}

- (NSMutableArray *)getColorSpecifiersWithFilter:(BOOL (^)(NSString *name))filter parser:(NSString *(^)(NSString *name))parser {
    NSMutableArray *specifiers = [NSMutableArray array];

    [Utilities loopUIColorWithBlock:^(unsigned int index, SEL selector, NSString *name, Method method, Class uiColorClass) {
        if (filter && !filter(name)) return;
        
        UIColor *colorInstance = [UIColor performSelector:selector];
        NSString *hexColor = [Utilities hexStringFromColor:colorInstance];
        NSString *parsedName = [self parseName:parser(name)];

        PSSpecifier *specifier = [self generateSpecifierWithName:name parsedName:parsedName hexColor:hexColor];
        [specifiers addObject:specifier];
    }];

    NSUserDefaults *preferences = [[NSUserDefaults alloc] initWithSuiteName:BUNDLE_ID];
    NSDictionary *extraColors = @{
        @"musicTintColor": [UIColor systemRedColor]
    };

    NSArray *extraColorNames = extraColors.allKeys;
    NSArray *extraColorDefaults = extraColors.allValues;

    for (unsigned int i = 0; i < [extraColors count]; i++) {
        NSString *name = extraColorNames[i];
        UIColor *originalColor = extraColorDefaults[i];
        if (filter && !filter(name)) continue;

        NSString *hexColor = [preferences objectForKey:name] ?: [Utilities hexStringFromColor:originalColor];
        NSString *parsedName = [self parseName:parser(name)];

        PSSpecifier *specifier = [self generateSpecifierWithName:name parsedName:parsedName hexColor:hexColor];
        [specifiers addObject:specifier];
    }

    return specifiers;
}

@end