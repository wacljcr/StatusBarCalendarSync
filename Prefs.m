#import <UIKit/UIKit.h>
#import <notify.h>
#import <sys/utsname.h>
#define DIR @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar"
#define FILE1 DIR @"/state.plist"
#define ACK DIR @"/receipt.plist"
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
-(NSString*)tableView:(UITableView*)t titleForFooterInSection:(NSInteger)s{return s==0?_status:s==1?@"轻点编辑，左滑删除。优先日期过后自动选择最近的日期。":@"状态栏日历 1.0.29-11";}
-(UITableViewCell*)tableView:(UITableView*)t cellForRowAtIndexPath:(NSIndexPath*)i{UITableViewCell *c=[[UITableViewCell alloc]initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];if(!i.section){c.textLabel.text=@"点按时间显示日历";UISwitch *s=[UISwitch new];s.on=_enabled;[s addTarget:self action:@selector(toggle:) forControlEvents:UIControlEventValueChanged];c.accessoryView=s;}else if(i.section==1&&i.row<_events.count){NSDictionary *x=_events[i.row];c.textLabel.text=x[@"name"];c.detailTextLabel.text=x[@"date"];c.accessoryType=[_pin isEqual:x[@"id"]]?UITableViewCellAccessoryCheckmark:UITableViewCellAccessoryDisclosureIndicator;}else{c.textLabel.text=i.section==1?@"＋ 添加特别日子":i.row?@"复制诊断日记":@"重新同步";c.textLabel.textColor=UIColor.systemBlueColor;}return c;}
-(BOOL)tableView:(UITableView*)t canEditRowAtIndexPath:(NSIndexPath*)i{return i.section==1&&i.row<_events.count;}
-(void)tableView:(UITableView*)t commitEditingStyle:(UITableViewCellEditingStyle)style forRowAtIndexPath:(NSIndexPath*)i{if(style==UITableViewCellEditingStyleDelete){if([_pin isEqual:_events[i.row][@"id"]])self.pin=@"";[_events removeObjectAtIndex:i.row];[self save];}}
-(void)tableView:(UITableView*)t didSelectRowAtIndexPath:(NSIndexPath*)i{[t deselectRowAtIndexPath:i animated:YES];if(i.section==2){if(!i.row){[self save];return;}struct utsname u;uname(&u);
#if defined(__arm64e__)
 NSString *a=@"arm64e";
#else
 NSString *a=@"arm64";
#endif
 UIPasteboard.generalPasteboard.string=[NSString stringWithFormat:@"状态栏日历 1.0.29-11\n%s iOS %@ RootHide %@\n%@\n%@",u.machine,UIDevice.currentDevice.systemVersion,a,_status,[_history componentsJoinedByString:@"\n"]];[t cellForRowAtIndexPath:i].textLabel.text=@"诊断已复制";return;}
 if(!i.section)return;NSInteger j=i.row;NSDictionary *e=j<_events.count?_events[j]:nil;NSString *key=e[@"id"]?:NSUUID.UUID.UUIDString;
 UIAlertController *p=[UIAlertController alertControllerWithTitle:@"特别日子" message:@"日期格式：2026-12-31" preferredStyle:UIAlertControllerStyleAlert];[p addTextFieldWithConfigurationHandler:^(UITextField *v){v.placeholder=@"名称";v.text=e[@"name"]; }];[p addTextFieldWithConfigurationHandler:^(UITextField *v){v.placeholder=@"年-月-日";v.text=e[@"date"];v.keyboardType=UIKeyboardTypeNumbersAndPunctuation;}];
 __weak UIAlertController *weak=p;
 for(int b=0;b<2;b++){[p addAction:[UIAlertAction actionWithTitle:b?@"保存并优先倒计时":@"普通保存" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action){NSString *name=[weak.textFields.firstObject.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];NSString *day=weak.textFields.lastObject.text;NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";NSDate *d=[f dateFromString:day];if(!name.length||!d||![[f stringFromDate:d] isEqual:day]){self.status=@"未保存：请检查名称和日期格式";[t reloadData];return;}self.events[j]=@{@"name":name,@"date":day,@"id":key};if(b)self.pin=key;else if([self.pin isEqual:key])self.pin=@"";[self save];}]];}
 [p addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];[self presentViewController:p animated:YES completion:nil];}
@end
