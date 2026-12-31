#import <Cocoa/Cocoa.h>
#import <CoreGraphics/CoreGraphics.h>

@interface ToastPanel : NSPanel
@end
@implementation ToastPanel
- (BOOL)canBecomeKeyWindow { return NO; }
- (BOOL)canBecomeMainWindow { return NO; }
@end

static NSRect ghosttyBounds(void) {
    for (NSDictionary *w in CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID))) {
        if (![w[(__bridge NSString *)kCGWindowOwnerName] isEqualToString:@"Ghostty"] || [w[(__bridge NSString *)kCGWindowLayer] intValue] != 0) continue;
        CGRect r;
        if (!CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(__bridge NSString *)kCGWindowBounds], &r) || r.size.width < 300 || r.size.height < 140) continue;
        r.origin.y = NSScreen.screens.firstObject.frame.size.height - CGRectGetMaxY(r);
        return r;
    }
    return NSZeroRect;
}

static BOOL bitMageActive(void) {
    NSString *root = NSProcessInfo.processInfo.environment[@"XDG_CONFIG_HOME"];
    if (!root.length) root = [NSHomeDirectory() stringByAppendingPathComponent:@".config"];
    NSString *path = [root stringByAppendingPathComponent:@"ghostty/active-theme.conf"];
    NSString *state = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:NULL];
    return [[state componentsSeparatedByString:@"\n"].firstObject isEqualToString:@"theme = bit-mage"];
}

static void styleCard(NSPanel *panel, BOOL bitMage) {
    NSColor *ink = bitMage ? [NSColor colorWithSRGBRed:0 green:1 blue:0 alpha:1]
                          : [NSColor colorWithSRGBRed:0 green:43./255 blue:54./255 alpha:1];
    NSColor *paper = bitMage ? [NSColor colorWithSRGBRed:.0196 green:.0196 blue:.0196 alpha:.5]
                            : [NSColor colorWithSRGBRed:253./255 green:246./255 blue:227./255 alpha:1];
    panel.contentView.layer.backgroundColor = paper.CGColor;
    panel.contentView.layer.borderColor = ink.CGColor;
    NSTextField *label = (NSTextField *)panel.contentView.subviews.firstObject;
    label.textColor = ink;
}
static NSPanel *card(NSString *name) {
    NSPanel *p = [[ToastPanel alloc] initWithContentRect:NSZeroRect styleMask:NSWindowStyleMaskBorderless | NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
    p.opaque = NO;
    p.backgroundColor = NSColor.clearColor;
    p.hasShadow = NO;
    p.ignoresMouseEvents = YES;
    p.hidesOnDeactivate = NO;
    p.level = NSFloatingWindowLevel;
    p.collectionBehavior = NSWindowCollectionBehaviorMoveToActiveSpace | NSWindowCollectionBehaviorFullScreenAuxiliary | NSWindowCollectionBehaviorTransient | NSWindowCollectionBehaviorIgnoresCycle;
    NSView *body = p.contentView;
    body.wantsLayer = YES;
    body.layer.borderWidth = 1;

    NSString *handle = [name hasPrefix:@"@"] ? name : [@"@" stringByAppendingString:name];
    NSTextField *label = [NSTextField wrappingLabelWithString:[@"✓  " stringByAppendingString:handle]];
    label.font = [NSFont fontWithName:@"Iosevka-Term-Slab-Medium" size:15]
        ?: [NSFont monospacedSystemFontOfSize:15 weight:NSFontWeightMedium];
    label.lineBreakMode = NSLineBreakByWordWrapping;

    const CGFloat padX = 10, padY = 7;
    CGFloat labelWidth = MIN(252, ceil(label.cell.cellSize.width));
    CGFloat labelHeight = ceil([label.cell cellSizeForBounds:NSMakeRect(0, 0, labelWidth, CGFLOAT_MAX)].height);
    const CGFloat boxScale = 1.5;
    // Cap width to fit even the narrowest Ghostty window we target.
    CGFloat width = MIN(280, ceil(boxScale * (labelWidth + 2 * padX)));
    CGFloat height = ceil(boxScale * (labelHeight + 2 * padY));
    [p setContentSize:NSMakeSize(width, height)];
    label.frame = NSMakeRect(floor((width - labelWidth) / 2), floor((height - labelHeight) / 2), labelWidth, labelHeight);
    [body addSubview:label];
    return p;
}

// The GUI agent and all producers share a per-user queue. Atomic writes keep
// the reader from seeing partial requests. No process waits for a toast timer.
int main(int argc, char **argv) { @autoreleasepool {
    NSFileManager *fm = NSFileManager.defaultManager;
    NSURL *queue = [[fm URLsForDirectory:NSCachesDirectory inDomains:NSUserDomainMask].firstObject
        URLByAppendingPathComponent:@"autolith-toast" isDirectory:YES];
    NSError *error = nil;
    if (![fm createDirectoryAtURL:queue withIntermediateDirectories:YES
                       attributes:@{NSFilePosixPermissions: @0700} error:&error]) {
        fprintf(stderr, "%s\n", error.localizedDescription.UTF8String);
        return 1;
    }
    if (argc == 2 || (argc == 3 && strcmp(argv[1], "show") == 0)) {
        BOOL clear = argc == 2 && strcmp(argv[1], "clear") == 0;
        if (argc == 2 && !clear) return 2;
        NSString *name = clear ? @"" : [NSString stringWithUTF8String:argv[2]];
        if (!clear && !name.length) return 2;
        NSString *filename = [NSString stringWithFormat:@"%020.6f-%@.toast",
                              NSDate.date.timeIntervalSince1970, NSUUID.UUID.UUIDString];
        return ![name writeToURL:[queue URLByAppendingPathComponent:filename]
                      atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    }
    if (argc != 1) return 2;

    [NSApplication.sharedApplication setActivationPolicy:NSApplicationActivationPolicyAccessory];
    NSMutableArray<NSPanel *> *cards = [NSMutableArray array];
    NSSound *ting = [[NSSound alloc] initWithContentsOfFile:@"/System/Library/Sounds/Ping.aiff"
                                              byReference:YES];
    void (^layout)(void) = ^{
        BOOL active = [NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier
                       isEqualToString:@"com.mitchellh.ghostty"];
        NSRect r = active ? ghosttyBounds() : NSZeroRect;
        CGFloat top = NSMaxY(r) - 38;
        for (NSPanel *p in cards) {
            CGFloat y = top - NSHeight(p.frame);
            top = y - 10;
            if (NSIsEmptyRect(r) || y < NSMinY(r) + 12) {
                if (p.visible) [p orderOut:nil];
            } else {
                [p setFrameOrigin:NSMakePoint(NSMaxX(r) - 18 - NSWidth(p.frame), y)];
                if (!p.visible) [p orderFrontRegardless];
            }
        }
    };
    [NSTimer scheduledTimerWithTimeInterval:.2 repeats:YES block:^(NSTimer *timer) {
        NSArray *files = [[fm contentsOfDirectoryAtPath:queue.path error:NULL]
                          sortedArrayUsingSelector:@selector(compare:)];
        BOOL newToast = NO;
        for (NSString *file in files) {
            if (![file.pathExtension isEqualToString:@"toast"]) continue;
            NSURL *url = [queue URLByAppendingPathComponent:file];
            NSString *name = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
            [fm removeItemAtURL:url error:NULL];
            if (!name) continue;
            if (!name.length) {
                for (NSPanel *p in cards) [p orderOut:nil];
                [cards removeAllObjects];
                continue;
            }
            NSTimeInterval age = NSDate.date.timeIntervalSince1970 - file.doubleValue;
            if (age >= 30) continue;
            NSPanel *p = card(name);
            [cards addObject:p];
            newToast = YES;
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((30 - MAX(age, 0)) * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                [p orderOut:nil]; [cards removeObject:p]; layout();
            });
        }
        if (newToast && !ting.isPlaying) [ting play];
        if (cards.count) {
            BOOL bitMage = bitMageActive();
            for (NSPanel *panel in cards) styleCard(panel, bitMage);
            layout();
        }
    }];
    [NSApp run];
} return 0; }
