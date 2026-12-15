#import "Calendar.h"
#import <stdlib.h>
#import <string.h>
static UIWindow *clockWin;
static void trace(NSString *s){ @try{ [s writeToFile:ROOT @"clock.txt" atomically:YES encoding:NSUTF8StringEncoding error:nil]; }@catch(NSException *e){} }
static UIWindowScene *active(void){
 for(UIScene *s in UIApplication.sharedApplication.connectedScenes) if([s isKindOfClass:UIWindowScene.class] && s.activationState==UISceneActivationStateForegroundActive && ((UIWindowScene*)s).screen==UIScreen.mainScreen) return (UIWindowScene*)s;
 return nil;
}
@interface WSCClockButton:UIButton @end
@implementation WSCClockButton
-(void)calendarTap{
 @try{dispatch_async(dispatch_get_main_queue(),^{@try{
  trace(@"已收到时间点击");
  if(popup){closePanel();return;}
  UIWindowScene *s=active(); if(!s||!reloadState()){trace(@"场景未激活或已关闭");return;}
  UIWindow *w=[[UIWindow alloc]initWithWindowScene:s];w.frame=s.coordinateSpace.bounds;w.backgroundColor=UIColor.clearColor;w.windowLevel=UIWindowLevelStatusBar+14;
  WSCPanel *vc=[WSCPanel new]; w.rootViewController=vc;popup=w;w.hidden=NO;[vc.view layoutIfNeeded];trace(vc.view.window==w?@"日历视图已挂载":@"日历视图未挂载");
 }@catch(NSException *e){closePanel();trace(@"日历显示异常");}});}@catch(NSException *e){}
}
@end
static void refresh(void){@try{
 UIWindowScene *s=active();
 if(!s||!reloadState()||!UIInterfaceOrientationIsPortrait(s.interfaceOrientation)||s.statusBarManager.statusBarHidden){clockWin.hidden=YES;closePanel();trace(@"等待竖屏活动场景或启用");return;}
 if(clockWin.windowScene!=s){clockWin.hidden=YES;closePanel();clockWin=[[UIWindow alloc]initWithWindowScene:s];clockWin.windowLevel=UIWindowLevelStatusBar+2;clockWin.backgroundColor=UIColor.clearColor;
 UIViewController *vc=[UIViewController new];WSCClockButton *b=[WSCClockButton new];b.backgroundColor=UIColor.clearColor;b.accessibilityLabel=@"打开日历";[b addTarget:b action:@selector(calendarTap) forControlEvents:UIControlEventTouchUpInside];vc.view=b;clockWin.rootViewController=vc;}
 CGFloat h=s.statusBarManager.statusBarFrame.size.height;if(h<20||h>65)h=47;
 clockWin.frame=CGRectMake(22,MAX(0,h-38),80,36);clockWin.hidden=NO;trace(@"时间按钮已就绪");
 }@catch(NSException *e){clockWin.hidden=YES;closePanel();trace(@"时间按钮初始化异常");}}
static void later(void){dispatch_after(dispatch_time(DISPATCH_TIME_NOW,250*NSEC_PER_MSEC),dispatch_get_main_queue(),^{refresh();});}
__attribute__((constructor)) static void initCalendar(void){
 if(strcmp(getprogname(),"SpringBoard"))return;
 dispatch_async(dispatch_get_main_queue(),^{@try{
 static int token;notify_register_dispatch("com.wa1y.StatusBarCalendar.v29.changed",&token,dispatch_get_main_queue(),^(int t){later();});
 for(NSString *n in @[UISceneDidActivateNotification,UISceneWillDeactivateNotification,UIApplicationDidChangeStatusBarFrameNotification,UIDeviceOrientationDidChangeNotification])[[NSNotificationCenter defaultCenter]addObserverForName:n object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note){@try{later();}@catch(NSException *e){}}];
 later();dispatch_after(dispatch_time(DISPATCH_TIME_NOW,3*NSEC_PER_SEC),dispatch_get_main_queue(),^{refresh();});
 }@catch(NSException *e){}});
}
