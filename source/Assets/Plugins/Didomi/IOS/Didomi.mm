#import <Foundation/Foundation.h>
#import <Didomi/Didomi-Swift.h>

#pragma mark - C interface

char* cStringCopy(const char* string){

     if (string == NULL){
          return NULL;
     }

     char* res = (char*)malloc(strlen(string)+1);
     strcpy(res, string);
     return res;
}

/**
 Method used to create a dictionary based on an instance of DDMUserStatusIDs.
 */
NSDictionary<NSString *, NSArray<NSString *> *> * CreateDictionaryFromStatusIDs(DDMUserStatusIDs *ids)
{
    return @{
        @"enabled": [[ids enabled] allObjects],
        @"disabled": [[ids disabled] allObjects]
    };
}

int convertBoolToInt(bool value)
{
    return value ? 1 : 0;
}

char* ConvertSetToJsonText(NSSet<NSString *> * dataSet)
{
   NSArray<NSString *> * dataArray= [dataSet allObjects ];

   NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dataArray options:NSJSONWritingPrettyPrinted error:nil];

   NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];

   return cStringCopy([jsonString UTF8String]);
}

char* ConvertComplexDictionaryArrayToJsonText(NSArray<NSDictionary *> * dataArray)
{
   NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dataArray options:NSJSONWritingPrettyPrinted error:nil];

   NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];

   return cStringCopy([jsonString UTF8String]);
}

/**
 Method used to create a string from a dictionary that doesn't have the form <NSString *, NSString *>.
 */
char* ConvertComplexDictionaryToString(NSDictionary * dataDict)
{
   NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dataDict options:NSJSONWritingPrettyPrinted error:nil];
   NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
   return cStringCopy([jsonString UTF8String]);
}

/**
 Method used to map regulation configuration from DDMRegulationConfiguration to a NSDictionary.
 The class is nested in the Swift `Regulation` enum (`Regulation.Configuration`), so the generated
 Didomi-Swift.h header only forward-declares it (no @interface). Its @objc properties are read
 through key-value coding instead of direct messages.
 */
NSDictionary* MapRegulationConfigurationToDictionary(DDMRegulationConfiguration *regulationConfiguration) {
    NSObject *configuration = (NSObject *)regulationConfiguration;
    NSNumber *mixed = [configuration valueForKey:@"mixed"];
    return @{
        @"id": [configuration valueForKey:@"id"] ?: [NSNull null],
        @"versionId": [configuration valueForKey:@"versionId"] ?: [NSNull null],
        @"numericalId": [configuration valueForKey:@"numericalId"] ?: [NSNull null],
        @"regulationName": [configuration valueForKey:@"regulationName"] ?: [NSNull null],
        @"tokenStorageName": [configuration valueForKey:@"tokenStorageName"] ?: [NSNull null],
        @"mixed": [NSNumber numberWithInt: convertBoolToInt([mixed boolValue])]
    };
}

/**
 Method used to map the widget that collected the consent from DDMSourceWidget to a NSDictionary.
 */
NSDictionary* MapSourceWidgetToDictionary(DDMSourceWidget *widget) {
    return @{
        @"type": [widget type] ?: [NSNull null],
        @"id": [widget id] ?: [NSNull null],
        @"version_id": [widget versionID] ?: [NSNull null]
    };
}

/**
 Method used to map current user status from DDMCurrentUserStatus to a JSON string.
 */
char* MapCurrentUserStatus(DDMCurrentUserStatus *currentUserStatus) {
    // String properties
    NSString *userID = [currentUserStatus userID];
    NSString *created = [currentUserStatus created];
    NSString *updated = [currentUserStatus updated];
    NSString *consentString = [currentUserStatus consentString];
    NSString *additionalConsent = [currentUserStatus additionalConsent];
    // Enum becomes integer in Objective-C
    NSInteger regulation = [currentUserStatus regulation];
    NSString *didomiDCS = [currentUserStatus didomiDCS];
    NSString *gppString = [currentUserStatus gppString];
    DDMRegulationConfiguration *regulationConfiguration = [currentUserStatus regulationConfiguration];
    DDMSourceWidget *widget = [currentUserStatus widget];
    
    NSMutableDictionary *vendorsStatusJson = [NSMutableDictionary dictionary];
    NSDictionary<NSString *, DDMCurrentUserStatusVendor *> *vendorsStatus = [currentUserStatus vendors];
    for (NSString *key in [vendorsStatus allKeys]) {
        DDMCurrentUserStatusVendor *vendorStatus = vendorsStatus[key];
        vendorsStatusJson[key] = @{
            @"id": [vendorStatus id],
            @"enabled": [NSNumber numberWithInt: convertBoolToInt([vendorStatus enabled])]
        };
    }
    
    NSMutableDictionary *purposesStatusJson = [NSMutableDictionary dictionary];
    NSDictionary<NSString *, DDMCurrentUserStatusPurpose *> *purposesStatus = [currentUserStatus purposes];
    for (NSString *key in [purposesStatus allKeys]) {
        DDMCurrentUserStatusPurpose *purposeStatus = purposesStatus[key];
        purposesStatusJson[key] = @{
            @"id": [purposeStatus id],
            @"enabled": [NSNumber numberWithInt: convertBoolToInt([purposeStatus enabled])]
        };
    }
    
    NSDictionary *dictionary = @{
        @"user_id": userID,
        @"created" : created,
        @"updated": updated,
        @"consent_string": consentString,
        @"addtl_consent": additionalConsent,
        @"regulation": [NSNumber numberWithLong: regulation],
        @"didomi_dcs": didomiDCS,
        @"gpp_string": gppString,
        @"regulation_configuration": regulationConfiguration ? MapRegulationConfigurationToDictionary(regulationConfiguration) : [NSNull null],
        @"widget": widget ? MapSourceWidgetToDictionary(widget) : [NSNull null],
        @"purposes": purposesStatusJson,
        @"vendors": vendorsStatusJson
    };
    
    return ConvertComplexDictionaryToString(dictionary);
}

/**
 Map vendor status from DDMCurrentUserStatusVendor to a JSON string.
 */
char* MapCurrentUserStatusVendor(DDMCurrentUserStatusVendor *vendorStatus) {
    NSDictionary *vendorStatusJson = @{
        @"id": [vendorStatus id],
        @"enabled": [NSNumber numberWithInt: convertBoolToInt([vendorStatus enabled])]
    };
    return ConvertComplexDictionaryToString(vendorStatusJson);
}

/**
 Method used to map user status from DDMUserStatus to a JSON string.
 */
char* MapUserStatus(DDMUserStatus *userStatus) {
    // String properties
    NSString *userID = [userStatus userID];
    NSString *created = [userStatus created];
    NSString *updated = [userStatus updated];
    NSString *consentString = [userStatus consentString];
    NSString *additionalConsent = [userStatus additionalConsent];
    // Enum becomes integer in Objective-C
    NSInteger regulation = [userStatus regulation];
    NSString *didomiDCS = [userStatus didomiDCS];
    
    DDMUserStatusPurposes *purposeStatus = [userStatus purposes];
    DDMUserStatusVendors *vendorsStatus = [userStatus vendors];
    
    NSDictionary *dictionary = @{
        @"user_id": userID,
        @"created" : created,
        @"updated": updated,
        @"consent_string": consentString,
        @"addtl_consent": additionalConsent,
        @"regulation": [NSNumber numberWithLong: regulation],
        @"didomi_dcs": didomiDCS,
        @"purposes": @{
            @"consent": CreateDictionaryFromStatusIDs([purposeStatus consent]),
            @"legitimate_interest": CreateDictionaryFromStatusIDs([purposeStatus legitimateInterest]),
            @"global": CreateDictionaryFromStatusIDs([purposeStatus global]),
            @"essential": [[purposeStatus essential] allObjects]
        },
        @"vendors": @{
            @"consent": CreateDictionaryFromStatusIDs([vendorsStatus consent]),
            @"legitimate_interest": CreateDictionaryFromStatusIDs([vendorsStatus legitimateInterest]),
            @"global": CreateDictionaryFromStatusIDs([vendorsStatus global]),
            @"global_consent": CreateDictionaryFromStatusIDs([vendorsStatus globalConsent]),
            @"global_li": CreateDictionaryFromStatusIDs([vendorsStatus globalLegitimateInterest])
        }
    };
    
    return ConvertComplexDictionaryToString(dictionary);
}

/**
 Method used to map purpose from DDMPurpose to a NSDictionary
 */
NSDictionary* MapPurposeToDictionary(DDMPurpose *purpose) {
    NSString *id = [purpose id];
    NSString *name = [purpose name];
    NSString *descriptionText = [purpose descriptionText];
    
    return @{
        @"id": id,
        @"name" : name,
        @"descriptionText": descriptionText
    };
}

/**
 Method used to map purpose from DDMPurpose to a JSON string.
 */
char* MapPurposeToJsonText(DDMPurpose *purpose) {
    NSDictionary *dictionary = MapPurposeToDictionary(purpose);
    return ConvertComplexDictionaryToString(dictionary);
}

id ObjectOrNull(id object) {
  return object ?: [NSNull null];
}

/**
 Method used to map vendor from DDMVendor to a Dictionary.
 */
NSDictionary* MapVendorToDictionary(DDMVendor *vendor) {
    NSString *id = [vendor id];
    NSString *name = [vendor name];
    NSString *policyUrl = [vendor policyUrl];

    NSArray<NSString *> * purposeIDs = [[vendor purposeIDs] allObjects];
    NSArray<NSString *> * legIntPurposeIDs = [[vendor legIntPurposeIDs] allObjects];
    NSArray<NSString *> * featureIDs = [[vendor featureIDs] allObjects];
    NSArray<NSString *> * flexiblePurposeIDs = [[vendor flexiblePurposeIDs] allObjects];
    NSArray<NSString *> * specialPurposeIDs = [[vendor specialPurposeIDs] allObjects];
    NSArray<NSString *> * specialFeatureIDs = [[vendor specialFeatureIDs] allObjects];

    NSDictionary *vendorNamespacesJson = nil;
    DDMVendorNamespaces *namespaces = [vendor namespaces];
    if (namespaces) {
        vendorNamespacesJson = @{
            @"iab2": ObjectOrNull(namespaces.iab2),
        };
    }

    NSMutableArray<NSDictionary *> *vendorUrlsJson = [NSMutableArray array];
    NSArray<DDMVendorURL *> *vendorUrls = [vendor urls];
    if (vendorUrls) {
        for (DDMVendorURL *vendorUrl in vendorUrls) {
            [vendorUrlsJson addObject: @{
                @"langId": ObjectOrNull([vendorUrl langID]),
                @"privacy": ObjectOrNull([vendorUrl privacy]),
                @"legIntClaim": ObjectOrNull([vendorUrl legIntClaim])
            }];
        }
    }
    
    return @{
        @"id": id,
        @"name" : name,
        @"namespaces" : ObjectOrNull(vendorNamespacesJson),
        @"policyUrl": ObjectOrNull(policyUrl),
        @"purposeIds": purposeIDs,
        @"legIntPurposeIds": legIntPurposeIDs,
        @"featureIds": featureIDs,
        @"flexiblePurposeIds": flexiblePurposeIDs,
        @"specialPurposeIds": specialPurposeIDs,
        @"specialFeatureIds": specialFeatureIDs,
        @"urls": ObjectOrNull(vendorUrlsJson)
    };
}

/**
 Method used to map vendor from DDMVendor to a JSON string.
 */
char* MapVendorToJsonText(DDMVendor *vendor) {
    NSDictionary *dictionary = MapVendorToDictionary(vendor);
    return ConvertComplexDictionaryToString(dictionary);
}

/**
 * Objective-C++ code that exposes the SDK interface to Unity C#
 * When adding a new function from the SDK, update this file to also
 * reference that new function
 */

extern "C" {

void setupUI() {
  [[Didomi shared] setupUIWithContainerController:UnityGetGLViewController()];
}

NSString* _Nonnull CreateNSString ( char* string)
{
    return [NSString stringWithUTF8String:string ?: ""];
}

NSString* _Nullable CreateNSStringNullable ( char* string)
{
    if(string==NULL)
    {
        return NULL;
    }
    
    return [NSString stringWithUTF8String:string ?: NULL];
}

char* ConvertPurposeArrayToJsonText(NSArray<DDMPurpose *> * dataArray)
{
    NSMutableArray<NSDictionary *> * jsonArray= [NSMutableArray arrayWithCapacity:dataArray.count ];
    
    for (DDMPurpose *purpose in dataArray) {
        [jsonArray addObject: MapPurposeToDictionary(purpose)];
    }

    return ConvertComplexDictionaryArrayToJsonText(jsonArray);
}

char* ConvertVendorArrayToJsonText(NSArray<DDMVendor *> * dataArray)
{
    NSMutableArray<NSDictionary *> * jsonArray= [NSMutableArray arrayWithCapacity:dataArray.count ];
    
    for (DDMVendor *vendor in dataArray) {
        [jsonArray addObject: MapVendorToDictionary(vendor)];
    }

    return ConvertComplexDictionaryArrayToJsonText(jsonArray);
}

void setUserAgent(char* name, char* version)
{
    [[Didomi shared] setUserAgentWithName: CreateNSString(name) version:CreateNSString(version)];
}

// True when the SDK was initialized with handleConsentUIAutomatically = false. In automatic mode, the iOS SDK also
// triggers onConsentUIFinished (e.g. standalone preferences closed): the consent UI events are then ignored,
// as on Android where they are only triggered in manual mode.
static BOOL isManualConsentUIMode = NO;

void initializeWithParameters(char* apiKey, char* localConfigurationPath, char* remoteConfigurationURL, char* providerId, bool disableDidomiRemoteConfig, char* languageCode, char* noticeId, char* countryCode, char* regionCode, bool isUnderage, char* sdkPath, char* apiPath, bool handleConsentUIAutomatically)
{
    if (!handleConsentUIAutomatically) {
        // The iOS SDK has no initializer combining handleConsentUIAutomatically with sdkPath / apiPath
        if (sdkPath != NULL || apiPath != NULL) {
            NSLog(@"Didomi - Warning: sdkPath and apiPath are ignored on iOS when handleConsentUIAutomatically is false");
        }
        DidomiInitializeParameters *parameters = [[DidomiInitializeParameters alloc]
            initWithApiKey: CreateNSString(apiKey)
            localConfigurationPath: CreateNSStringNullable(localConfigurationPath)
            remoteConfigurationURL: CreateNSStringNullable(remoteConfigurationURL)
            providerID: CreateNSStringNullable(providerId)
            disableDidomiRemoteConfig: disableDidomiRemoteConfig
            languageCode: CreateNSStringNullable(languageCode)
            noticeID: CreateNSStringNullable(noticeId)
            countryCode: CreateNSStringNullable(countryCode)
            regionCode: CreateNSStringNullable(regionCode)
            isUnderage: isUnderage
            handleConsentUIAutomatically: NO
        ];
        isManualConsentUIMode = YES;
        [[Didomi shared] initialize: parameters];
        return;
    }

    DidomiInitializeParameters *parameters = [[DidomiInitializeParameters alloc]
        initWithApiKey: CreateNSString(apiKey)
        localConfigurationPath: CreateNSStringNullable(localConfigurationPath)
        remoteConfigurationURL: CreateNSStringNullable(remoteConfigurationURL)
        providerID: CreateNSStringNullable(providerId)
        disableDidomiRemoteConfig: disableDidomiRemoteConfig
        languageCode: CreateNSStringNullable(languageCode)
        noticeID: CreateNSStringNullable(noticeId)
        countryCode: CreateNSStringNullable(countryCode)
        regionCode: CreateNSStringNullable(regionCode)
        isUnderage: isUnderage
        sdkPath: CreateNSStringNullable(sdkPath)
        apiPath: CreateNSStringNullable(apiPath)
    ];
    isManualConsentUIMode = NO;
    [[Didomi shared] initialize: parameters];
}

int isReady()
{
    return convertBoolToInt([[Didomi shared] isReady]);
}

char* getTranslatedText(char* key)
{
    NSString *returnString = [[Didomi shared] getTranslatedTextWithKey: CreateNSString(key)];

    return cStringCopy([returnString UTF8String]);
}

char* getCurrentUserStatus()
{
    Didomi *didomi = [Didomi shared];
    DDMCurrentUserStatus *currentUserStatus = [didomi getCurrentUserStatus];
    return MapCurrentUserStatus(currentUserStatus);
}

char* getUserStatus()
{
    Didomi *didomi = [Didomi shared];
    DDMUserStatus *userStatus = [didomi getUserStatus];
    return MapUserStatus(userStatus);
}

int getApplicableRegulation()
{
    Didomi *didomi = [Didomi shared];
    // Enum becomes integer in Objective-C
    return [didomi applicableRegulation];
}

char* getApplicableRegulationConfiguration()
{
    DDMRegulationConfiguration *regulationConfiguration = [[Didomi shared] applicableRegulationConfiguration];
    if (regulationConfiguration) {
        return ConvertComplexDictionaryToString(MapRegulationConfigurationToDictionary(regulationConfiguration));
    }
    return nil;
}

char* getUserCountryCode()
{
    NSString *countryCode = [Didomi shared].userCountryCode;
    return cStringCopy([countryCode UTF8String]);
}

char* getUserRegionCode()
{
    NSString *regionCode = [Didomi shared].userRegionCode;
    return cStringCopy([regionCode UTF8String]);
}

void hideNotice()
{
    [[Didomi shared] hideNotice];
}

void hidePreferences()
{
    [[Didomi shared] hidePreferences];
}

int isConsentRequired()
{
    return convertBoolToInt([[Didomi shared] isConsentRequired]);
}

int isPreferencesVisible()
{
    return convertBoolToInt([[Didomi shared] isPreferencesVisible]);
}

int isNoticeVisible()
{
    return convertBoolToInt([[Didomi shared] isNoticeVisible]);
}

void showPreferences(int intView)
{
    [[Didomi shared] showPreferencesWithController:(UnityGetGLViewController()) view:(Views)intView];
}

void showWidget(char* widgetId, char* layerName)
{
    DidomiWidgetParameters *parameters = [[DidomiWidgetParameters alloc]
        initWithWidgetID:CreateNSStringNullable(widgetId)
        layerName:CreateNSStringNullable(layerName)];
    [[Didomi shared] showWidgetWithController:(UnityGetGLViewController()) parameters:parameters];
}

void hideWidget()
{
    [[Didomi shared] hideWidget];
}

int isWidgetVisible(char* widgetId)
{
    DidomiWidgetParameters *parameters = [[DidomiWidgetParameters alloc] initWithWidgetID:CreateNSStringNullable(widgetId)];
    return convertBoolToInt([[Didomi shared] isWidgetVisibleWithParameters:parameters]);
}

int isUserConsentStatusPartial()
{
    return convertBoolToInt([[Didomi shared] isUserConsentStatusPartial]);
}

int isUserStatusPartial()
{
    return convertBoolToInt([[Didomi shared] isUserStatusPartial]);
}

int isUserLegitimateInterestStatusPartial()
{
    return convertBoolToInt([[Didomi shared] isUserLegitimateInterestStatusPartial]);
}

void reset()
{
    [[Didomi shared] reset];
}

int setUserAgreeToAll()
{
    return convertBoolToInt([[Didomi shared] setUserAgreeToAll]);
}

int setUserDisagreeToAll()
{
    return convertBoolToInt([[Didomi shared] setUserDisagreeToAll]);
}

int shouldConsentBeCollected()
{
    return convertBoolToInt([[Didomi shared] shouldConsentBeCollected]);
}

int shouldUserStatusBeCollected()
{
    return convertBoolToInt([[Didomi shared] shouldUserStatusBeCollected]);
}

void showNotice()
{
    [[Didomi shared] showNotice];
}

#pragma mark - Manual consent UI mode

// View controller received in the last onConsentUIReady event, kept until its onConsentUIFinished event
static UIViewController *pendingConsentUIController = nil;
// Consent UI view controllers presented by the plugin
static NSMutableArray<UIViewController *> *consentUIControllersPresentedByPlugin = [[NSMutableArray alloc] init];

static void RunOnMainThread(void (^block)(void))
{
    if ([NSThread isMainThread]) {
        block();
    } else {
        dispatch_async(dispatch_get_main_queue(), block);
    }
}

static UIWindow *GetKeyWindow(void)
{
    if (@available(iOS 13.0, tvOS 13.0, *)) {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) {
                continue;
            }
            for (UIWindow *window in ((UIWindowScene *)scene).windows) {
                if (window.isKeyWindow) {
                    return window;
                }
            }
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return [UIApplication sharedApplication].keyWindow;
#pragma clang diagnostic pop
}

static UIViewController *GetTopMostViewController(void)
{
    UIViewController *controller = GetKeyWindow().rootViewController ?: UnityGetGLViewController();
    while (controller.presentedViewController != nil) {
        controller = controller.presentedViewController;
    }
    return controller;
}

/**
 Whether a consent UI presented by the plugin is still displayed (the controllers that are no longer presented are forgotten).
 */
static BOOL IsConsentUIPresentedByPlugin(void)
{
    NSIndexSet *dismissed = [consentUIControllersPresentedByPlugin indexesOfObjectsPassingTest:^BOOL(UIViewController *controller, NSUInteger index, BOOL *stop) {
        return controller.presentingViewController == nil;
    }];
    [consentUIControllersPresentedByPlugin removeObjectsAtIndexes:dismissed];
    return consentUIControllersPresentedByPlugin.count > 0;
}

static void PresentConsentUIController(UIViewController *controller)
{
    if (controller.presentingViewController != nil) {
        NSLog(@"Didomi - showConsentUI: the consent UI is already displayed");
        return;
    }
    UIViewController *presenter = GetTopMostViewController();
    if (presenter == nil) {
        NSLog(@"Didomi - Unable to display the consent UI: no view controller to present it from");
        return;
    }
    // UIKit rejects a presentation while the top-most controller is being presented or dismissed: present once the
    // transition is over: retry on the next main loop turn, once UIKit has updated the hierarchy
    void (^retry)(void) = ^{
        dispatch_async(dispatch_get_main_queue(), ^{
            if (pendingConsentUIController == controller) {
                PresentConsentUIController(controller);
            }
        });
    };
    id<UIViewControllerTransitionCoordinator> coordinator = presenter.transitionCoordinator;
    if (coordinator != nil) {
        [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
            retry();
        }];
        return;
    }
    if (presenter.isBeingPresented || presenter.isBeingDismissed) {
        retry();
        return;
    }
    // The controller keeps the modalPresentationStyle set by the SDK.
    // It stays pending until it is displayed, so that a failed presentation can be retried
    [consentUIControllersPresentedByPlugin addObject:controller];
    [presenter presentViewController:controller animated:YES completion:^{
        if (pendingConsentUIController == controller) {
            pendingConsentUIController = nil;
        }
    }];
}

/**
 Dismiss a consent UI presented by the plugin, once its presentation is over if it is still animating.
 */
static void DismissConsentUIController(UIViewController *controller)
{
    id<UIViewControllerTransitionCoordinator> coordinator = controller.transitionCoordinator;
    if (coordinator != nil) {
        [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
            DismissConsentUIController(controller);
        }];
        return;
    }
    // Ask the presenting controller: dismissing a controller that presented another one would only dismiss the latter.
    // This also dismisses the controllers presented over it, whose finished event the SDK may skip: forget them
    [controller.presentingViewController dismissViewControllerAnimated:YES completion:^{
        IsConsentUIPresentedByPlugin();
    }];
}

static void HandleConsentUIReady(DDMUIEvent * _Nullable event)
{
    UIViewController *controller = event.viewController;
    if (controller == nil) {
        return;
    }
    pendingConsentUIController = controller;
    // e.g. the preferences presented over a notice displayed by the plugin
    if (IsConsentUIPresentedByPlugin()) {
        PresentConsentUIController(controller);
    }
}

static void HandleConsentUIFinished(DDMUIEvent * _Nullable event)
{
    UIViewController *controller = event.viewController;
    if (controller == nil) {
        // No controller in the event: end the whole session
        pendingConsentUIController = nil;
        NSArray<UIViewController *> *controllers = [consentUIControllersPresentedByPlugin copy];
        [consentUIControllersPresentedByPlugin removeAllObjects];
        for (UIViewController *presented in controllers) {
            DismissConsentUIController(presented);
        }
        return;
    }
    if (pendingConsentUIController == controller) {
        pendingConsentUIController = nil;
    }
    // Dismiss only what the plugin presented. The SDK also triggers this event for controllers it presented itself
    // (e.g. preferences in automatic mode), and dismissing one of them makes it trigger the event again.
    // Forget the controller before dismissing it for the same reason.
    if (![consentUIControllersPresentedByPlugin containsObject:controller]) {
        return;
    }
    [consentUIControllersPresentedByPlugin removeObject:controller];
    DismissConsentUIController(controller);
}

void showConsentUI()
{
    RunOnMainThread(^{
        if (pendingConsentUIController == nil) {
            NSLog(@"Didomi - showConsentUI: no consent UI to display (wait for the ConsentUIReady event)");
            return;
        }
        PresentConsentUIController(pendingConsentUIController);
    });
}

char* getJavaScriptForWebView()
{
    NSString *returnString = [[Didomi shared] getJavaScriptForWebViewWithExtra:@""];

    return cStringCopy([returnString UTF8String]);
}

char* getRequiredPurposeIds()
{
    NSSet<NSString *> * dataSet=[[Didomi shared] getRequiredPurposeIds];
    
    return ConvertSetToJsonText(dataSet);
}

char* getRequiredPurposes()
{
    NSArray<DDMPurpose *> * dataSet=[[Didomi shared] getRequiredPurposes];
    return ConvertPurposeArrayToJsonText(dataSet);
}

char* getPurpose(char* purposeId)
{
    DDMPurpose *purpose = [[Didomi shared] getPurposeWithPurposeId:CreateNSString(purposeId)];
    if (purpose) {
        return MapPurposeToJsonText(purpose);
    }
    return nil;
}

char* getRequiredVendorIds()
{
    NSSet<NSString *> * dataSet=[[Didomi shared] getRequiredVendorIds];
    
    return ConvertSetToJsonText(dataSet);
}

char* getRequiredVendors()
{
    NSArray<DDMVendor *> * dataSet=[[Didomi shared] getRequiredVendors];
    return ConvertVendorArrayToJsonText(dataSet);
}

char* getVendor(char* vendorId)
{
    DDMVendor *vendor = [[Didomi shared] getVendorWithVendorId:CreateNSString(vendorId)];
    if (vendor) {
        return MapVendorToJsonText(vendor);
    }
    return nil;
}

int getTotalVendorCount()
{
    return [[Didomi shared] getTotalVendorCount];
}

int getIABVendorCount()
{
    return [[Didomi shared] getIABVendorCount];
}

int getNonIABVendorCount()
{
    return [[Didomi shared] getNonIABVendorCount];
}
 
char* convertDictionaryToJsonText( NSDictionary<NSString *, NSString *> * dataDict)
{
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dataDict options:NSJSONWritingPrettyPrinted error:nil];
    
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];

    return cStringCopy([jsonString UTF8String]);
}

char* getText(char* key)
{
    NSDictionary<NSString *, NSString *> * dataDict=[[Didomi shared] getTextWithKey:CreateNSString(key)];
    
    if(dataDict == nil)
    {
        return cStringCopy([@"" UTF8String]);
    }

    return convertDictionaryToJsonText(dataDict);
}

NSSet<NSString *> * ConvertJsonToSet(char* jsonText)
{
    NSString *jsonString=CreateNSString(jsonText);

    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    
    NSArray *jsonArray = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];

    NSSet<NSString *> * retval= [[NSSet alloc] initWithArray:jsonArray];

    return retval;
}

NSArray<NSString *> * ConvertJsonToArray(char* jsonText)
{
    NSString *jsonString=CreateNSString(jsonText);

    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    
    NSArray<NSString *> *jsonArray = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];

    return jsonArray;
}

BOOL GetBoolField(NSDictionary *data, NSString *key)
{
    NSNumber *fieldValue = data[key];
    return [fieldValue boolValue];
}

NSDictionary<NSString *, DDMCurrentUserStatusPurpose *> * ConvertJsonToCurrentUserStatusPurposes(char* jsonText)
{
    NSString *jsonString=CreateNSString(jsonText);

    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    
    NSDictionary *jsonDictionary = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];

    NSMutableDictionary *convertedDictionary = [NSMutableDictionary dictionary];
    for (NSString *key in jsonDictionary) {
        NSDictionary *jsonPurpose = jsonDictionary[key];
        DDMCurrentUserStatusPurpose *purpose = [[DDMCurrentUserStatusPurpose alloc] initWithId:jsonPurpose[@"id"] enabled:GetBoolField(jsonPurpose, @"enabled")];
        [convertedDictionary setObject:purpose forKey:key];
    }

    return convertedDictionary;
}

NSDictionary<NSString *, DDMCurrentUserStatusVendor *> * ConvertJsonToCurrentUserStatusVendors(char* jsonText)
{
    NSString *jsonString=CreateNSString(jsonText);

    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    
    NSDictionary *jsonDictionary = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];

    NSMutableDictionary *convertedDictionary = [NSMutableDictionary dictionary];
    for (NSString *key in jsonDictionary) {
        NSDictionary *jsonVendor = jsonDictionary[key];
        DDMCurrentUserStatusVendor *vendor = [[DDMCurrentUserStatusVendor alloc] initWithId:jsonVendor[@"id"] enabled:GetBoolField(jsonVendor, @"enabled")];
        [convertedDictionary setObject:vendor forKey:key];
    }

    return convertedDictionary;
}

int setUserStatus(char* enabledConsentPurposeIds, char* disabledConsentPurposeIds, char* enabledLIPurposeIds, char* disabledLIPurposeIds, char* enabledConsentVendorIds, char* disabledConsentVendorIds, char* enabledLIVendorIds, char* disabledLIVendorIds)
{
    NSSet<NSString *> * enabledConsentPurposeIdsSet=ConvertJsonToSet(enabledConsentPurposeIds);
    NSSet<NSString *> * disabledConsentPurposeIdsSet=ConvertJsonToSet(disabledConsentPurposeIds);
    NSSet<NSString *> * enabledLIPurposeIdsSet=ConvertJsonToSet(enabledLIPurposeIds);
    NSSet<NSString *> * disabledLIPurposeIdsSet=ConvertJsonToSet(disabledLIPurposeIds);
    NSSet<NSString *> * enabledConsentVendorIdsSet=ConvertJsonToSet(enabledConsentVendorIds);
    NSSet<NSString *> * disabledConsentVendorIdsSet=ConvertJsonToSet(disabledConsentVendorIds);
    NSSet<NSString *> * enabledLIVendorIdsSet=ConvertJsonToSet(enabledLIVendorIds);
    NSSet<NSString *> * disabledLIVendorIdsSet=ConvertJsonToSet(disabledLIVendorIds);

    bool result = [[Didomi shared] setUserStatusWithEnabledConsentPurposeIds:enabledConsentPurposeIdsSet disabledConsentPurposeIds:disabledConsentPurposeIdsSet enabledLIPurposeIds:enabledLIPurposeIdsSet disabledLIPurposeIds:disabledLIPurposeIdsSet enabledConsentVendorIds:enabledConsentVendorIdsSet disabledConsentVendorIds:disabledConsentVendorIdsSet enabledLIVendorIds:enabledLIVendorIdsSet disabledLIVendorIds:disabledLIVendorIdsSet];
    return convertBoolToInt(result);
}

int setUserStatus1(BOOL purposesConsentStatus, BOOL purposesLIStatus, BOOL vendorsConsentStatus, BOOL vendorsLIStatus)
{
    bool result = [[Didomi shared] setUserStatusWithPurposesConsentStatus:purposesConsentStatus purposesLIStatus:purposesLIStatus vendorsConsentStatus:vendorsConsentStatus vendorsLIStatus:vendorsLIStatus];
    return convertBoolToInt(result);
}

int setCurrentUserStatus(char* purposesStatus, char* vendorsStatus)
{
    DDMCurrentUserStatus *status = [[DDMCurrentUserStatus alloc ] initWithPurposes:ConvertJsonToCurrentUserStatusPurposes(purposesStatus) vendors:ConvertJsonToCurrentUserStatusVendors(vendorsStatus)];
    Didomi *didomi = [Didomi shared];
    bool result = [didomi setCurrentUserStatusWithCurrentUserStatus:status];
    return convertBoolToInt(result);
}

int commitCurrentUserStatusTransaction(
    char* enabledVendorIds,
    char* disabledVendorIds,
    char* enabledPurposeIds,
    char* disabledPurposeIds
)
{
    NSArray<NSString *> * enabledVendorIdsArray = ConvertJsonToArray(enabledVendorIds);
    NSArray<NSString *> * disabledVendorIdsArray = ConvertJsonToArray(disabledVendorIds);
    NSArray<NSString *> * enabledPurposeIdsArray = ConvertJsonToArray(enabledPurposeIds);
    NSArray<NSString *> * disabledPurposeIdsArray = ConvertJsonToArray(disabledPurposeIds);

    CurrentUserStatusTransaction* transaction = [[Didomi shared] openCurrentUserStatusTransaction];
    [transaction enableVendors: enabledVendorIdsArray];
    [transaction disableVendors: disabledVendorIdsArray];
    [transaction enablePurposes: enabledPurposeIdsArray];
    [transaction disablePurposes: disabledPurposeIdsArray];

    bool result = [transaction commit];
    return convertBoolToInt(result);
}

UserAuthParams * ConvertJsonObjectToUserAuthParams(NSDictionary* jsonObject) {
    if (jsonObject == NULL) {
        return nil;
    }
    id _Nullable initializationVector = jsonObject[@"iv"];
    
    id expiration = jsonObject[@"expiration"];
    if ([expiration respondsToSelector:@selector(doubleValue)]) {
        double expirationValue = [expiration doubleValue];
        
        if (initializationVector == NULL) {
            // iv not present, Auth uses Hash
            return [[UserAuthWithHashParams alloc]
                    initWithId: jsonObject[@"id"]
                    algorithm: jsonObject[@"algorithm"]
                    secretID: jsonObject[@"secretId"]
                    digest: jsonObject[@"digest"]
                    salt: jsonObject[@"salt"]
                    legacyExpiration: expirationValue
            ];
        } else {
            // iv is present, Auth uses Encryption
            return [[UserAuthWithEncryptionParams alloc]
                    initWithId: jsonObject[@"id"]
                    algorithm: jsonObject[@"algorithm"]
                    secretID: jsonObject[@"secretId"]
                    initializationVector: initializationVector
                    legacyExpiration: expirationValue
            ];
        }
    } else {
        if (initializationVector == NULL) {
            // iv not present, Auth uses Hash
            return [[UserAuthWithHashParams alloc]
                    initWithId: jsonObject[@"id"]
                    algorithm: jsonObject[@"algorithm"]
                    secretID: jsonObject[@"secretId"]
                    digest: jsonObject[@"digest"]
                    salt: jsonObject[@"salt"]
            ];
        } else {
            // iv is present, Auth uses Encryption
            return [[UserAuthWithEncryptionParams alloc]
                    initWithId: jsonObject[@"id"]
                    algorithm: jsonObject[@"algorithm"]
                    secretID: jsonObject[@"secretId"]
                    initializationVector: initializationVector
            ];
        }
    }
}

id<UserAuth> ConvertJsonObjectToUserAuth(NSDictionary* jsonObject) {
    if (jsonObject == nil || [jsonObject isKindOfClass:[NSNull class]]) {
        return nil;
    }

    id _Nullable algorithm = jsonObject[@"algorithm"];
    if (algorithm == NULL) {
        return [[UserAuthWithoutParams alloc] initWithId: jsonObject[@"id"]];
    } else {
        return ConvertJsonObjectToUserAuthParams(jsonObject);
    }
}

NSArray<UserAuthParams *> * ConvertJsonArrayToUserAuthParamsArray(NSArray* jsonArray)
{
    if (jsonArray == NULL) {
        return nil;
    }

    NSMutableArray *paramsArray = [NSMutableArray array];
    
    for (NSDictionary *jsonObject in jsonArray) {
        UserAuthParams *params = ConvertJsonObjectToUserAuthParams(jsonObject);
        [paramsArray addObject:params];
    }

    return paramsArray;
}

DidomiUserContext * ConvertJsonObjectToUserContext(NSDictionary* jsonObject) {
    if (jsonObject == nil || [jsonObject isKindOfClass:[NSNull class]]) {
        return nil;
    }

    id attributes = jsonObject[@"attributes"];
    id variables = jsonObject[@"variables"];
    id age = jsonObject[@"age"];
    id isLoggedIn = jsonObject[@"isLoggedIn"];
    return [[DidomiUserContext alloc]
            initWithAttributes: attributes == [NSNull null] ? nil : attributes
            variables: variables == [NSNull null] ? nil : variables
            age: age == [NSNull null] ? nil : age
            isLoggedIn: isLoggedIn == [NSNull null] ? nil : isLoggedIn
    ];
}

DidomiUserParameters * ConvertJsonObjectToDidomiUserParameters(NSDictionary* jsonObject, UIViewController* _Nullable containerController) {
    DidomiUserContext *userContext = ConvertJsonObjectToUserContext(jsonObject[@"userContext"]);
    id isUnderage = jsonObject[@"isUnderage"];
    NSArray* synchronizedUsers = jsonObject[@"synchronizedUsers"];
    BOOL hasMultiUsers = (synchronizedUsers != nil);
    if ([isUnderage isKindOfClass:[NSNumber class]]) {
        if (hasMultiUsers) {
            return [[DidomiMultiUserParameters alloc]
                    initWithUserAuth: ConvertJsonObjectToUserAuth(jsonObject[@"userAuth"])
                    dcsUserAuth: ConvertJsonObjectToUserAuthParams(jsonObject[@"dcsUserAuth"])
                    synchronizedUsers: ConvertJsonArrayToUserAuthParamsArray(synchronizedUsers)
                    containerController: containerController
                    isUnderage: isUnderage
                    userContext: userContext
            ];
        } else {
            return [[DidomiUserParameters alloc]
                    initWithUserAuth: ConvertJsonObjectToUserAuth(jsonObject[@"userAuth"])
                    dcsUserAuth: ConvertJsonObjectToUserAuthParams(jsonObject[@"dcsUserAuth"])
                    containerController: containerController
                    isUnderage: isUnderage
                    userContext: userContext
            ];
        }
    } else if ([isUnderage isKindOfClass:[NSNull class]] || isUnderage == nil) {
        if (hasMultiUsers) {
            return [[DidomiMultiUserParameters alloc]
                    initWithUserAuth: ConvertJsonObjectToUserAuth(jsonObject[@"userAuth"])
                    dcsUserAuth: ConvertJsonObjectToUserAuthParams(jsonObject[@"dcsUserAuth"])
                    synchronizedUsers: ConvertJsonArrayToUserAuthParamsArray(synchronizedUsers)
                    containerController: containerController
                    userContext: userContext
            ];
        } else {
            return [[DidomiUserParameters alloc]
                    initWithUserAuth: ConvertJsonObjectToUserAuth(jsonObject[@"userAuth"])
                    dcsUserAuth: ConvertJsonObjectToUserAuthParams(jsonObject[@"dcsUserAuth"])
                    containerController: containerController
                    userContext: userContext
            ];
        }
    }
    return nil;
}

DidomiUserParameters * ConvertJsonToDidomiUserParameters(NSString* jsonString, UIViewController* _Nullable containerController)
{
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *jsonObject = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];

    return ConvertJsonObjectToDidomiUserParameters(jsonObject, containerController);
}

void setUser(char* userParametersJson)
{
    DidomiUserParameters* userParameters = ConvertJsonToDidomiUserParameters(CreateNSString(userParametersJson), nil);
    [[Didomi shared] setUser:userParameters];
}

void setUserAndSetupUI(char* userParametersJson)
{
    DidomiUserParameters* userParameters = ConvertJsonToDidomiUserParameters(CreateNSString(userParametersJson), UnityGetGLViewController());
    [[Didomi shared] setUser:userParameters];
}

void clearUser()
{
    return [[Didomi shared] clearUser];
}

void updateSelectedLanguage(char* languageCode)
{
    return [[Didomi shared] updateSelectedLanguageWithLanguageCode: CreateNSString(languageCode)];
}

typedef void  (*callback_function)(void);

void onReady(callback_function pFunc)
{
    [[Didomi shared] onReadyWithCallback:^{
          pFunc();
      }];
}

typedef void  (*callback_error_function)( void);

void onError(callback_error_function errorFunc)
{
    [[Didomi shared] onErrorWithCallback:^(DDMErrorEvent * _Nonnull){
          errorFunc();
      }];
}

static DDMEventListener *eventListener = [[DDMEventListener alloc]init];

char* convertNSStringToCString(NSString * _Nullable nsString)
{
    if (nsString == NULL)
        return NULL;

    const char* nsStringUtf8 = [nsString UTF8String];
    // Create a null terminated C string on the heap so that our string's memory isn't wiped out right after method's return
    char* cString = (char*)malloc(strlen(nsStringUtf8) + 1);
    strcpy(cString, nsStringUtf8);

    return cString;
}

int syncAcknowledgedCallbackIndex = 0;
NSMutableDictionary<NSNumber*, DDMSyncReadyEvent*> *syncAcknowledgedCallbacks = [[NSMutableDictionary alloc] init];

// Implement a function that matches the function pointer type
int syncAcknowledgedCallback(int eventIndex) {
    NSNumber *key = @(eventIndex);
    DDMSyncReadyEvent *event = [syncAcknowledgedCallbacks objectForKey:key];
    syncAcknowledgedCallbacks[key] = nil;
    if (!event) {
        NSLog(@"Error: Event callback not found");
        return -1;
    }
    return event.syncAcknowledged() ? 1 : 0;
}

void removeSyncAcknowledgedCallback(int eventIndex) {
    syncAcknowledgedCallbacks[@(eventIndex)] = nil;
}

void addEventListener( void (*event_listener_handler) (int, char *), void (*sync_ready_event_listener_handler) (int, char *, int, int), void (*integration_error_event_listener_handler) (int, char *, char *), void (*show_widget_event_listener_handler) (int, char *, char *), void (*widget_switch_layer_event_listener_handler) (int, char *, char *, char *), void (*widget_custom_action_event_listener_handler) (int, char *, char *, char *), void (*widget_error_event_listener_handler) (int, char *, char *))
{

    if(eventListener==nil)
    {
        eventListener = [[DDMEventListener alloc]init];
    }

    eventListener.onConsentChanged = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onHideNotice = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onReady = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onError = ^(DDMErrorEvent * errorEvent){

        int errorEventEnumValue = 1000;
        event_listener_handler(errorEventEnumValue , convertNSStringToCString(errorEvent.descriptionText));

    };

    eventListener.onShowNotice = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onHidePreferences = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onShowPreferences = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onNoticeClickAgree = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onNoticeClickDisagree = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onNoticeClickMoreInfo = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onNoticeClickViewVendors = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onNoticeClickPrivacyPolicy = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onNoticeClickViewSPIPurposes = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickAgreeToAll = ^(enum DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickDisagreeToAll = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickViewPurposes = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickAgreeToAllPurposes = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickDisagreeToAllPurposes = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickResetAllPurposes = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickPurposeAgree = ^(DDMEventType eventType, NSString * _Nullable purposeId){

        event_listener_handler(eventType, convertNSStringToCString(purposeId));

    };

    eventListener.onPreferencesClickPurposeDisagree = ^(DDMEventType eventType, NSString * _Nullable purposeId){

        event_listener_handler(eventType, convertNSStringToCString(purposeId));

    };
    
    eventListener.onPreferencesClickCategoryAgree = ^(DDMEventType eventType, NSString * _Nullable categoryId){

        event_listener_handler(eventType, convertNSStringToCString(categoryId));

    };

    eventListener.onPreferencesClickCategoryDisagree = ^(DDMEventType eventType, NSString * _Nullable categoryId){

        event_listener_handler(eventType, convertNSStringToCString(categoryId));

    };

    eventListener.onPreferencesClickViewVendors = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickSaveChoices = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickSPIPurposeAgree = ^(DDMEventType eventType, NSString * _Nullable purposeId){

        event_listener_handler(eventType, convertNSStringToCString(purposeId));

    };

    eventListener.onPreferencesClickSPIPurposeDisagree = ^(DDMEventType eventType, NSString * _Nullable purposeId){

        event_listener_handler(eventType, convertNSStringToCString(purposeId));

    };
    
    eventListener.onPreferencesClickSPICategoryAgree = ^(DDMEventType eventType, NSString * _Nullable categoryId){

        event_listener_handler(eventType, convertNSStringToCString(categoryId));

    };

    eventListener.onPreferencesClickSPICategoryDisagree = ^(DDMEventType eventType, NSString * _Nullable categoryId){

        event_listener_handler(eventType, convertNSStringToCString(categoryId));

    };
    
    eventListener.onPreferencesClickSPIPurposeSaveChoices = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };

    eventListener.onPreferencesClickAgreeToAllVendors = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickDisagreeToAllVendors = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onPreferencesClickVendorAgree = ^(DDMEventType eventType, NSString * _Nullable vendorId){

        event_listener_handler(eventType, convertNSStringToCString(vendorId));

    };

    eventListener.onPreferencesClickVendorDisagree = ^(DDMEventType eventType, NSString * _Nullable vendorId){

        event_listener_handler(eventType, convertNSStringToCString(vendorId));

    };

    eventListener.onPreferencesClickVendorSaveChoices = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onSyncDone = ^(DDMEventType eventType, NSString * _Nullable organizationUserId){

        event_listener_handler(eventType, convertNSStringToCString(organizationUserId));

    };
    
    eventListener.onSyncReady = ^(DDMSyncReadyEvent * event){
        int eventIndex = syncAcknowledgedCallbackIndex++;
        syncAcknowledgedCallbacks[@(eventIndex)] = event;
        
        char * organizationUserId = convertNSStringToCString([event organizationUserId]);
        sync_ready_event_listener_handler(DDMEventTypeSyncReady, organizationUserId, [event statusApplied], eventIndex);
        
    };
    
    eventListener.onSyncError = ^(DDMEventType eventType, NSString * _Nullable error){

        event_listener_handler(eventType, convertNSStringToCString(error));

    };
    
    eventListener.onLanguageUpdated = ^(DDMEventType eventType, NSString * _Nullable languageCode){

        event_listener_handler(eventType, convertNSStringToCString(languageCode));

    };
    
    eventListener.onLanguageUpdateFailed = ^(DDMEventType eventType, NSString * _Nullable reason){

        event_listener_handler(eventType, convertNSStringToCString(reason));

    };
    
    eventListener.onDCSSignatureError = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onDCSSignatureReady = ^(DDMEventType eventType){

        event_listener_handler(eventType, NULL);

    };
    
    eventListener.onIntegrationError = ^(DDMIntegrationErrorEvent * event){

        char * integrationName = convertNSStringToCString([event integrationName]);
        char * reason = convertNSStringToCString([event reason]);

        integration_error_event_listener_handler(DDMEventTypeIntegrationError, integrationName, reason);

    };

    // The iOS SDK exposes the property as `widgetID` while the Android SDK uses `widgetId`.
    // It is mapped to `widgetId` on the C# side so that both platforms share the same event class.
    eventListener.onShowWidget = ^(DDMShowWidgetEvent * event){

        char * widgetId = convertNSStringToCString([event widgetID]);
        char * layerName = convertNSStringToCString([event layerName]);

        show_widget_event_listener_handler(DDMEventTypeShowWidget, widgetId, layerName);

    };

    eventListener.onHideWidget = ^(DDMHideWidgetEvent * event){

        event_listener_handler(DDMEventTypeHideWidget, NULL);

    };

    eventListener.onWidgetSwitchLayer = ^(DDMWidgetSwitchLayerEvent * event){

        char * widgetId = convertNSStringToCString([event widgetID]);
        char * layerName = convertNSStringToCString([event layerName]);
        char * targetLayerName = convertNSStringToCString([event targetLayerName]);

        widget_switch_layer_event_listener_handler(DDMEventTypeWidgetSwitchLayer, widgetId, layerName, targetLayerName);

    };

    eventListener.onWidgetCustomAction = ^(DDMWidgetCustomActionEvent * event){

        char * widgetId = convertNSStringToCString([event widgetID]);
        char * layerName = convertNSStringToCString([event layerName]);
        char * customActionId = convertNSStringToCString([event customActionID]);

        widget_custom_action_event_listener_handler(DDMEventTypeWidgetCustomAction, widgetId, layerName, customActionId);

    };

    eventListener.onWidgetError = ^(DDMWidgetErrorEvent * event){

        char * widgetId = convertNSStringToCString([event widgetID]);
        char * reason = convertNSStringToCString([event reason]);

        widget_error_event_listener_handler(DDMEventTypeWidgetError, widgetId, reason);

    };

    eventListener.onConsentUIReady = ^(DDMUIEvent * _Nullable event){

        if (!isManualConsentUIMode) {
            return;
        }
        HandleConsentUIReady(event);
        event_listener_handler(DDMEventTypeOnConsentUIReady, NULL);

    };

    eventListener.onConsentUIFinished = ^(DDMUIEvent * _Nullable event){

        if (!isManualConsentUIMode) {
            return;
        }
        // Dismiss the consent UI presented by the plugin before notifying the app
        HandleConsentUIFinished(event);
        event_listener_handler(DDMEventTypeOnConsentUIFinished, NULL);

    };

   [[Didomi shared] addEventListenerWithListener:eventListener];

}

void addVendorStatusListener( char* vendorId, void (*vendor_status_listener_handler) (char *))
{
    [[Didomi shared] addVendorStatusListenerWithId: CreateNSString(vendorId) :^(DDMCurrentUserStatusVendor * _Nonnull vendorStatus){
        char *vendorStatusJson = MapCurrentUserStatusVendor(vendorStatus);
        vendor_status_listener_handler(vendorStatusJson);
    }];
}

void removeVendorStatusListener( char* vendorId)
{
    [[Didomi shared] removeVendorStatusListenerWithId: CreateNSString(vendorId)];
}

void resetDidomi()
{
    Didomi * didomi = [Didomi shared];
    if ([didomi isReady]) {
        [didomi reset];
        [didomi clearUser];
    }
    if (eventListener != nil) {
        [didomi removeEventListenerWithListener:eventListener];
        eventListener = nil;
    }
    
    // Clear all values in NSUserDefaults
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSDictionary *dictionary = [defaults dictionaryRepresentation];
    for (NSString *key in dictionary) {
        [defaults removeObjectForKey:key];
    }
    [defaults synchronize];
}

}
