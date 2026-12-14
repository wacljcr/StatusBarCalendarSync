#import "Prefs.m"
@interface PSListController : UIViewController
@end
@interface WSCCalendarRoot : PSListController
@end
@implementation WSCCalendarRoot
-(NSArray *)specifiers { return @[]; }
-(void)viewDidLoad {
 [super viewDidLoad];
 self.title=@"状态栏日历";
 WSCSettings *editor=[[WSCSettings alloc] initWithStyle:UITableViewStyleInsetGrouped];
 [self addChildViewController:editor];
 UIView *v=editor.view;
 v.translatesAutoresizingMaskIntoConstraints=NO;
 [self.view addSubview:v];
 [NSLayoutConstraint activateConstraints:@[[v.topAnchor constraintEqualToAnchor:self.view.topAnchor],[v.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],[v.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],[v.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]]];
 [editor didMoveToParentViewController:self];
}
@end
