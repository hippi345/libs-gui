#include "Testing.h"

#include <Foundation/NSAutoreleasePool.h>
#include <math.h>

#include <AppKit/NSApplication.h>
#include <AppKit/NSButton.h>
#include <AppKit/NSPanel.h>
#include <AppKit/NSPopover.h>
#include <AppKit/NSView.h>
#include <AppKit/NSViewController.h>
#include <AppKit/NSWindow.h>

static NSWindow *
popoverPanel(NSPopover *popover)
{
  NSEnumerator *e = [[NSApp windows] objectEnumerator];
  NSWindow *w;

  (void)popover;
  while ((w = [e nextObject]) != nil)
    {
      if ([NSStringFromClass([w class]) isEqualToString: @"GSPopoverPanel"])
        {
          return w;
        }
    }
  return nil;
}

int
main(int argc, const char **argv)
{
  START_SET("NSPopover key window and positioning")

  NS_DURING
    [NSApplication sharedApplication];
  NS_HANDLER
    if ([[localException name] isEqualToString: NSInternalInconsistencyException])
      SKIP("It looks like GNUstep backend is not yet installed")
  NS_ENDHANDLER

  NS_DURING
    {
      NSWindow *window;
      NSButton *button;
      NSPopover *popover;
      NSViewController *vc;
      NSView *content;
      NSWindow *panel;
      NSRect buttonScreenRect;
      NSRect panelFrame;

      window = AUTORELEASE([[NSWindow alloc]
        initWithContentRect: NSMakeRect(200, 300, 360, 200)
                  styleMask: NSTitledWindowMask | NSClosableWindowMask
                    backing: NSBackingStoreBuffered
                      defer: NO]);
      [window orderFront: nil];

      button = AUTORELEASE([[NSButton alloc]
        initWithFrame: NSMakeRect(40, 80, 120, 28)]);
      [button setTitle: @"Show"];
      [[window contentView] addSubview: button];

      content = AUTORELEASE([[NSView alloc]
        initWithFrame: NSMakeRect(0, 0, 180, 70)]);
      vc = AUTORELEASE([[NSViewController alloc] init]);
      [vc setView: content];
      popover = AUTORELEASE([[NSPopover alloc] init]);
      [popover setContentViewController: vc];
      [popover setBehavior: NSPopoverBehaviorApplicationDefined];

      PASS(popoverPanel(popover) == nil,
           "popover panel does not exist before show");

      [popover showRelativeToRect: [button bounds]
                           ofView: button
                    preferredEdge: NSMinYEdge];

      panel = popoverPanel(popover);
      PASS(panel != nil, "showRelativeToRect: creates the popover panel");

      PASS([panel canBecomeKeyWindow],
           "popover panel can become key so fields inside accept typing");

      buttonScreenRect = [window convertRectToScreen:
        [button convertRect: [button bounds] toView: nil]];
      panelFrame = [panel frame];

      PASS(fabs(panelFrame.origin.x - buttonScreenRect.origin.x) < 2.0,
           "popover is horizontally aligned with the positioning view");
      PASS(panelFrame.origin.y < NSMinY(buttonScreenRect) + 1.0,
           "popover with NSMinYEdge sits below the positioning rect");
    }
  NS_HANDLER
    PASS(NO, "NSPopover key/positioning test raised an exception")
  NS_ENDHANDLER

  END_SET("NSPopover key window and positioning")
  return 0;
}