#include "Testing.h"

#include <Foundation/NSAutoreleasePool.h>

#include <AppKit/NSApplication.h>
#include <AppKit/NSGraphics.h>
#include <AppKit/NSPanel.h>
#include <AppKit/NSWindow.h>

/* Deferred panels (e.g. tool tips) must be in windowmaps before setwindowlevel:
   so libs-back can recognise GSTTPanel and set _NET_WM_WINDOW_TYPE_TOOLTIP. */

int
main(int argc, const char **argv)
{
  START_SET("NSWindow backend registration before setwindowlevel")

  NS_DURING
    [NSApplication sharedApplication];
  NS_HANDLER
    if ([[localException name] isEqualToString: NSInternalInconsistencyException])
      SKIP("It looks like GNUstep backend is not yet installed")
  NS_ENDHANDLER

  NS_DURING
    {
      NSPanel *panel;
      BOOL registered = NO;

      panel = AUTORELEASE([[NSPanel alloc]
        initWithContentRect: NSMakeRect(0, 0, 100, 25)
                  styleMask: NSBorderlessWindowMask
                    backing: NSBackingStoreBuffered
                      defer: YES]);
      [panel setLevel: NSPopUpMenuWindowLevel];
      [panel setFloatingPanel: YES];

      GSWindowRegistrationBeforeSetLevel = &registered;
      [panel orderFront: nil];
      GSWindowRegistrationBeforeSetLevel = NULL;

      PASS(registered,
           "deferred panel is registered before its window level is set");
      PASS(GSWindowWithNumber([panel windowNumber]) == panel,
           "GSWindowWithNumber finds the panel after ordering in");
    }
  NS_HANDLER
    GSWindowRegistrationBeforeSetLevel = NULL;
    PASS(NO, "ordering deferred panel raised an exception")
  NS_ENDHANDLER

  END_SET("NSWindow backend registration before setwindowlevel")
  return 0;
}