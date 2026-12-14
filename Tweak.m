#import "Calendar.h"
#import <stdlib.h>
#import <string.h>
@interface WSCClockTap:UITapGestureRecognizer<UIGestureRecognizerDelegate>
@end
@implementation WSCClockTap
-(BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t {
 @try{UIWindow *w=t.window;if(!w||popup)return NO;CGPoint p=[t locationInView:w];CGFloat h=w.windowScene.statusBarManager.statusBarFrame.size.height;return p.x>=40&&p.x<=w.bounds.size.width*.38&&p.y>=0&&p.y<=(h>0?h:47)+6;}@catch(NSException *e){return NO;}
}
-(BOOL)gestureRecognizer:(UIGestureRecognizer*)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer*)b{return YES;}
-(void)openCalendar:(UITapGestureRecognizer*)sender{
 @try{UIWindowScene *scene=sender.view.window.windowScene;dispatch_async(dispatch_get_main_queue(),^{@try{
 if(popup||!reloadState())return;
 UIWindow *win=scene?[[UIWindow alloc]initWithWindowScene:scene]:[[UIWindow alloc]initWithFrame:UIScreen.mainScreen.bounds];win.frame=UIScreen.mainScreen.bounds;win.windowLevel=UIWindowLevelStatusBar+12;win.backgroundColor=UIColor.clearColor;win.rootViewController=[WSCPanel new];popup=win;win.hidden=NO;
 }@catch(NSException *e){closePanel();}});}@catch(NSException *e){}
}
@end
static void attachClock(UIWindow *w){@try{if(![w isKindOfClass:UIWindow.class]||w==popup)return;for(id g in w.gestureRecognizers)if([g isKindOfClass:WSCClockTap.class])return;WSCClockTap *g=[WSCClockTap new];[g addTarget:g action:@selector(openCalendar:)];g.delegate=g;g.cancelsTouchesInView=NO;g.delaysTouchesEnded=NO;[w addGestureRecognizer:g];}@catch(NSException *e){}}
__attribute__((constructor)) static void initCalendar(void){
 if(strcmp(getprogname(),"SpringBoard"))return;
 dispatch_async(dispatch_get_main_queue(),^{@try{
 static int token;notify_register_dispatch("com.wa1y.StatusBarCalendar.v29.changed",&token,dispatch_get_main_queue(),^(int t){@try{reloadState();}@catch(NSException *e){}});
 [NSNotificationCenter.defaultCenter addObserverForName:UIWindowDidBecomeVisibleNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n){@try{attachClock(n.object);}@catch(NSException *e){}}];
 for(UIWindow *w in UIApplication.sharedApplication.windows)attachClock(w);
 for(UIScene *s in UIApplication.sharedApplication.connectedScenes)if([s isKindOfClass:UIWindowScene.class])for(UIWindow *w in ((UIWindowScene*)s).windows)attachClock(w);
 reloadState();}@catch(NSException *e){}});
}
