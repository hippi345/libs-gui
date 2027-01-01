#include "Testing.h"

#include <Foundation/NSAutoreleasePool.h>
#include <Foundation/NSString.h>
#include <math.h>

#include <AppKit/NSApplication.h>
#include <AppKit/NSImage.h>
#include <AppKit/NSToolbar.h>
#include <AppKit/NSToolbarItem.h>
#include <AppKit/NSWindow.h>

@class GSToolbarView;

@interface NSToolbar (EmptyLabelLayoutTest)
- (GSToolbarView *) _toolbarView;
@end

@interface TBEmptyLabelDelegate : NSObject
{
  BOOL _emptyLabels;
}
- (instancetype) initWithEmptyLabels: (BOOL)empty;
@end

@implementation TBEmptyLabelDelegate
- (instancetype) initWithEmptyLabels: (BOOL)empty
{
  self = [super init];
  if (self != nil)
    _emptyLabels = empty;
  return self;
}
- (NSToolbarItem *) toolbar: (NSToolbar *)tb
      itemForItemIdentifier: (NSString *)ident
  willBeInsertedIntoToolbar: (BOOL)flag
{
  NSToolbarItem *item = AUTORELEASE([[NSToolbarItem alloc]
    initWithItemIdentifier: ident]);

  [item setLabel: _emptyLabels ? @"" : ident];
  [item setImage: [NSImage imageNamed: @"NSApplicationIcon"]];
  return item;
}
- (NSArray *) toolbarAllowedItemIdentifiers: (NSToolbar *)tb
{
  return [NSArray arrayWithObjects: @"One", @"Two", nil];
}
- (NSArray *) toolbarDefaultItemIdentifiers: (NSToolbar *)tb
{
  return [self toolbarAllowedItemIdentifiers: tb];
}
@end

static CGFloat
toolbarHeight(NSWindow *w, NSToolbar *t)
{
  NSView *tv = (NSView *)[t _toolbarView];
  NSView *content = [w contentView];
  NSView *frameView = [content superview];

  return NSHeight([frameView bounds]) - NSMaxY([content frame]);
}

int
main(int argc, char **argv)
{
  START_SET("NSToolbar empty label layout")

  NS_DURING
    [NSApplication sharedApplication];
  NS_HANDLER
    if ([[localException name] isEqualToString: NSInternalInconsistencyException])
      SKIP("It looks like GNUstep backend is not yet installed")
  NS_ENDHANDLER

  NS_DURING
    {
      NSWindow *w1 = AUTORELEASE([[NSWindow alloc]
        initWithContentRect: NSMakeRect(100, 100, 400, 200)
                  styleMask: NSTitledWindowMask
                    backing: NSBackingStoreBuffered
                      defer: NO]);
      NSWindow *w2 = AUTORELEASE([[NSWindow alloc]
        initWithContentRect: NSMakeRect(550, 100, 400, 200)
                  styleMask: NSTitledWindowMask
                    backing: NSBackingStoreBuffered
                      defer: NO]);
      NSToolbar *iconOnly = AUTORELEASE([[NSToolbar alloc]
        initWithIdentifier: @"emptyLabelIconOnly"]);
      NSToolbar *emptyLabels = AUTORELEASE([[NSToolbar alloc]
        initWithIdentifier: @"emptyLabelIconAndLabel"]);
      CGFloat hIconOnly;
      CGFloat hEmptyLabels;

      [iconOnly setDelegate: AUTORELEASE([[TBEmptyLabelDelegate alloc]
        initWithEmptyLabels: YES])];
      [iconOnly setDisplayMode: NSToolbarDisplayModeIconOnly];
      [w1 setToolbar: iconOnly];
      [w1 orderFront: nil];

      [emptyLabels setDelegate: AUTORELEASE([[TBEmptyLabelDelegate alloc]
        initWithEmptyLabels: YES])];
      [emptyLabels setDisplayMode: NSToolbarDisplayModeIconAndLabel];
      [w2 setToolbar: emptyLabels];
      [w2 orderFront: nil];
      [w1 display];
      [w2 display];

      hIconOnly = toolbarHeight(w1, iconOnly);
      hEmptyLabels = toolbarHeight(w2, emptyLabels);

      PASS(fabs(hEmptyLabels - hIconOnly) < 3.0,
           "icon-and-label with empty labels is no taller than icon-only");
    }
  NS_HANDLER
    PASS(NO, "NSToolbar empty label layout raised an exception")
  NS_ENDHANDLER

  END_SET("NSToolbar empty label layout")
  return 0;
}