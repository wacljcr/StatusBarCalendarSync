#import <UIKit/UIKit.h>
#import <notify.h>
#import <sys/utsname.h>
#define DIR @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar"
#define FILE1 DIR @"/state.plist"
#define ACK DIR @"/receipt.plist"

// 特别日子编辑弹窗：名称输入 + 日期滚轮（同时钟闹钟样式）
@interface WSCDatePickerController : UIViewController
@property(copy) NSString *initialName,*initialDate;
@property(copy) void(^onSave)(NSString*,NSString*,BOOL);
@end
@implementation WSCDatePickerController{
 UITextField *nameField;
 UIDatePicker *picker;
}
- (void)viewDidLoad{
 [super viewDidLoad];
 self.view.backgroundColor=[UIColor systemBackgroundColor];
 self.modalPresentationStyle=UIModalPresentationFormSheet;
 self.preferredContentSize=CGSizeMake(340,430);
 UILabel *title=[UILabel new];title.text=@"特别日子";title.font=[UIFont boldSystemFontOfSize:17];title.textAlignment=NSTextAlignmentCenter;
 nameField=[UITextField new];nameField.placeholder=@"名称";nameField.borderStyle=UITextBorderStyleRoundedRect;nameField.text=_initialName;
 picker=[UIDatePicker new];picker.datePickerMode=UIDatePickerModeDate;
 if(@available(iOS 13.4,*))picker.preferredDatePickerStyle=UIDatePickerStyleWheels;
 NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";
 NSDate *d=[f dateFromString:_initialDate];picker.date=d?:[NSDate date];
 UILabel *hint=[UILabel new];hint.text=@"用滚轮选择日期";hint.font=[UIFont systemFontOfSize:12];hint.textColor=[UIColor secondaryLabelColor];
 UIButton *save=[UIButton buttonWithType:UIButtonTypeSystem];[save setTitle:@"保存" forState:UIControlStateNormal];
 UIButton *prio=[UIButton buttonWithType:UIButtonTypeSystem];[prio setTitle:@"保存并优先倒计时" forState:UIControlStateNormal];
 UIButton *cancel=[UIButton buttonWithType:UIButtonTypeSystem];[cancel setTitle:@"取消" forState:UIControlStateNormal];
 UIStackView *row=[UIStackView new];row.axis=UILayoutConstraintAxisHorizontal;row.spacing=8;row.distribution=UIStackViewDistributionFillEqually;
 [row addArrangedSubview:save];[row addArrangedSubview:prio];[row addArrangedSubview:cancel];
 UIStackView *stack=[UIStackView new];stack.axis=UILayoutConstraintAxisVertical;stack.spacing=14;
 [stack addArrangedSubview:title];[stack addArrangedSubview:nameField];[stack addArrangedSubview:picker];[stack addArrangedSubview:hint];[stack addArrangedSubview:row];
 stack.translatesAutoresizingMaskIntoConstraints=NO;
 [self.view addSubview:stack];
 [NSLayoutConstraint activateConstraints:@[
  [stack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:16],
  [stack.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
  [stack.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
  [nameField.heightAnchor constraintEqualToConstant:40],
  [picker.heightAnchor constraintEqualToConstant:200],
 ]];
 [cancel addTarget:self action:@selector(doCancel) forControlEvents:UIControlEventTouchUpInside];
 [save addTarget:self action:@selector(doSave) forControlEvents:UIControlEventTouchUpInside];
 [prio addTarget:self action:@selector(doPrio) forControlEvents:UIControlEventTouchUpInside];
}
- (NSString*)dateString{NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";return [f stringFromDate:picker.date];}
- (void)doCancel{[self dismissViewControllerAnimated:YES completion:nil];}
- (void)doSave{NSString *n=[nameField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];if(!n.length){nameField.layer.borderColor=UIColor.systemRedColor.CGColor;nameField.layer.borderWidth=1;return;}if(_onSave)_onSave(n,[self dateString],NO);[self dismissViewControllerAnimated:YES completion:nil];}
- (void)doPrio{NSString *n=[nameField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];if(!n.length){nameField.layer.borderColor=UIColor.systemRedColor.CGColor;nameField.layer.borderWidth=1;return;}if(_onSave)_onSave(n,[self dateString],YES);[self dismissViewControllerAnimated:YES completion:nil];}
@end

@interface WSCSettings:UITableViewController
@property(strong) NSMutableArray *events;
@property(copy) NSString *pin,*revision,*status;
@property BOOL enabled;
@property(strong) NSMutableArray *history;
@property(strong) id specifier;
@end
@implementation WSCSettings
-(id)initForContentSize:(CGSize)s{return [self initWithStyle:UITableViewStyleInsetGrouped];}
-(NSArray*)specifiers{return @[];}
-(void)reloadSpecifiers{[self.tableView reloadData];}
-(void)viewDidLoad{
 [super viewDidLoad]; self.title=@"状态栏日历"; self.history=[NSMutableArray array];
 NSDictionary *s=[NSDictionary dictionaryWithContentsOfFile:FILE1];if(!s)s=[[[NSUserDefaults alloc]initWithSuiteName:@"com.wa1y.StatusBarCalendar"] dictionaryForKey:@"sc27State"];
 self.events=[NSMutableArray array];self.pin=@"";self.enabled=YES;
 if([s[@"items"] isKindOfClass:NSArray.class]){for(id e in s[@"items"])if([e isKindOfClass:NSDictionary.class]&&[e[@"date"] isKindOfClass:NSString.class]&&[e[@"name"] isKindOfClass:NSString.class]){NSMutableDictionary *x=[e mutableCopy];if(![x[@"id"] isKindOfClass:NSString.class])x[@"id"]=NSUUID.UUID.UUIDString;[_events addObject:x];}if([s[@"pin"] isKindOfClass:NSString.class])self.pin=s[@"pin"];if([s[@"enabled"] isKindOfClass:NSNumber.class])self.enabled=[s[@"enabled"] boolValue];}
 [self save];}
-(void)save{
 self.revision=NSUUID.UUID.UUIDString;NSError *err=nil;
 BOOL ok=[[NSFileManager defaultManager] createDirectoryAtPath:DIR withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:&err]&&[@{@"revision":_revision,@"pin":_pin,@"enabled":@(_enabled),@"items":_events} writeToURL:[NSURL fileURLWithPath:FILE1] error:&err];
 self.status=ok?@"等待弹窗确认":[NSString stringWithFormat:@"保存失败（%ld），请重试",(long)err.code];
 [_history addObject:[NSString stringWithFormat:@"%@ save=%d count=%lu enabled=%d",NSDate.date,ok,(unsigned long)_events.count,_enabled]];if(_history.count>8)[_history removeObjectAtIndex:0];
 [self.tableView reloadData];if(!ok)return;notify_post("com.wa1y.StatusBarCalendar.v29.changed");
 NSString *r=self.revision;dispatch_after(dispatch_time(DISPATCH_TIME_NOW,NSEC_PER_SEC),dispatch_get_main_queue(),^{if([r isEqual:self.revision])[self check];});}
-(void)check{NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:ACK];BOOL ok=[d[@"revision"] isEqual:_revision]&&[d[@"enabled"] isEqual:@(_enabled)]&&[d[@"count"] isEqual:@(_events.count)];self.status=ok?@"弹窗已确认本次配置":@"尚未收到确认，请刷新或重新载入桌面";[self.tableView reloadData];}
-(void)toggle:(UISwitch*)s{self.enabled=s.on;[self save];}
-(NSInteger)numberOfSectionsInTableView:(UITableView*)t{return 3;}
-(NSInteger)tableView:(UITableView*)t numberOfRowsInSection:(NSInteger)s{return s==0?1:s==1?_events.count+1:2;}
-(NSString*)tableView:(UITableView*)t titleForHeaderInSection:(NSInteger)s{return @[@"日历",@"特别日子",@"同步与诊断"][s];}
-(NSString*)tableView:(UITableView*)t titleForFooterInSection:(NSInteger)s{return s==0?_status:s==1?@"轻点编辑，左滑删除。日期用滚轮选择，优先日期过后自动选择最近的日期。":@"状态栏日历 1.0.29-12";}
-(UITableViewCell*)tableView:(UITableView*)t cellForRowAtIndexPath:(NSIndexPath*)i{UITableViewCell *c=[[UITableViewCell alloc]initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];if(!i.section){c.textLabel.text=@"点按时间显示日历";UISwitch *s=[UISwitch new];s.on=_enabled;[s addTarget:self action:@selector(toggle:) forControlEvents:UIControlEventValueChanged];c.accessoryView=s;}else if(i.section==1&&i.row<_events.count){NSDictionary *x=_events[i.row];c.textLabel.text=x[@"name"];c.detailTextLabel.text=x[@"date"];c.accessoryType=[_pin isEqual:x[@"id"]]?UITableViewCellAccessoryCheckmark:UITableViewCellAccessoryDisclosureIndicator;}else{c.textLabel.text=i.section==1?@"＋ 添加特别日子":i.row?@"复制诊断日记":@"重新同步";c.textLabel.textColor=UIColor.systemBlueColor;}return c;}
-(BOOL)tableView:(UITableView*)t canEditRowAtIndexPath:(NSIndexPath*)i{return i.section==1&&i.row<_events.count;}
-(void)tableView:(UITableView*)t commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath*)i{if(style==UITableViewCellEditingStyleDelete){if([_pin isEqual:_events[i.row][@"id"]])self.pin=@"";[_events removeObjectAtIndex:i.row];[self save];}}
-(void)tableView:(UITableView*)t didSelectRowAtIndexPath:(NSIndexPath*)i{[t deselectRowAtIndexPath:i animated:YES];if(i.section==2){if(!i.row){[self save];return;}struct utsname u;uname(&u);
#if defined(__arm64e__)
 NSString *a=@"arm64e";
#else
 NSString *a=@"arm64";
#endif
 UIPasteboard.generalPasteboard.string=[NSString stringWithFormat:@"状态栏日历 1.0.29-12\n%s iOS %@ RootHide %@\n%@\n%@",u.machine,UIDevice.currentDevice.systemVersion,a,_status,[_history componentsJoinedByString:@"\n"]];[t cellForRowAtIndexPath:i].textLabel.text=@"诊断已复制";return;}
 if(!i.section)return;NSInteger j=i.row;NSDictionary *e=j<_events.count?_events[j]:nil;NSString *key=e[@"id"]?:NSUUID.UUID.UUIDString;
 WSCDatePickerController *pc=[WSCDatePickerController new];
 pc.initialName=e[@"name"];pc.initialDate=e[@"date"];
 __weak typeof(self) ws=self;
 pc.onSave=^(NSString *name,NSString *date,BOOL priority){
  if(!name.length){ws.status=@"未保存：请填写名称";[ws.tableView reloadData];return;}
  ws.events[j]=@{@"name":name,@"date":date,@"id":key};
  if(priority)ws.pin=key;else if([ws.pin isEqual:key])ws.pin=@"";
  [ws save];
 };
 [self presentViewController:pc animated:YES completion:nil];}
@end
