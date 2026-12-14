#import <UIKit/UIKit.h>
#import <notify.h>
#define ROOT @"/var/mobile/Library/Application Support/com.wa1y.StatusBarCalendar/"
static NSDictionary *state;
static UIWindow *popup;
static void closePanel(void){popup.hidden=YES;popup=nil;}
static BOOL reloadState(void){
 NSDictionary *d=[NSDictionary dictionaryWithContentsOfFile:ROOT @"state.plist"];
 if(![d[@"revision"] isKindOfClass:NSString.class]||![d[@"enabled"] isKindOfClass:NSNumber.class]||![d[@"items"] isKindOfClass:NSArray.class]){closePanel();state=nil;return NO;}
 for(id x in d[@"items"])if(![x isKindOfClass:NSDictionary.class]||![x[@"date"] isKindOfClass:NSString.class]||![x[@"name"] isKindOfClass:NSString.class]){closePanel();state=nil;return NO;}
 if(![state isEqual:d])closePanel();state=d;
 NSDictionary *ack=@{@"revision":d[@"revision"],@"enabled":d[@"enabled"],@"count":@([d[@"items"] count])};
 if(![ack isEqual:[NSDictionary dictionaryWithContentsOfFile:ROOT @"receipt.plist"]])[ack writeToFile:ROOT @"receipt.plist" atomically:YES];
 return [d[@"enabled"] boolValue];
}
static UILabel *label(UIView *v,CGRect r,NSString *s,CGFloat z){UILabel *l=[[UILabel alloc]initWithFrame:r];l.text=s;l.textAlignment=NSTextAlignmentCenter;l.font=[UIFont systemFontOfSize:z weight:UIFontWeightMedium];l.minimumScaleFactor=.62;l.adjustsFontSizeToFitWidth=YES;[v addSubview:l];return l;}
static NSString *lunar(NSDate *date){
 static NSCalendar *c;static NSArray *a;static dispatch_once_t once;dispatch_once(&once,^{c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierChinese];a=[@"初一 初二 初三 初四 初五 初六 初七 初八 初九 初十 十一 十二 十三 十四 十五 十六 十七 十八 十九 二十 廿一 廿二 廿三 廿四 廿五 廿六 廿七 廿八 廿九 三十" componentsSeparatedByString:@" "];});
 NSDateComponents *p=[c components:NSCalendarUnitMonth|NSCalendarUnitDay fromDate:date];if(p.day==1){NSString *m=[@"正二三四五六七八九十冬腊" substringWithRange:NSMakeRange(p.month-1,1)];return [NSString stringWithFormat:@"%@%@月",p.isLeapMonth?@"闰":@"",m];}return a[p.day-1];
}
@interface WSCPanel:UIViewController
@property(strong) NSDate *month;
@property(strong) UILabel *detail;
@end
@implementation WSCPanel
-(void)outside{closePanel();}
-(void)selectDay:(UIButton*)b{self.detail.text=b.accessibilityLabel;}
-(void)move:(UIButton*)b{NSCalendar *c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierGregorian];self.month=b.tag?[c dateByAddingUnit:NSCalendarUnitMonth value:b.tag toDate:self.month options:0]:nil;[self paint];}
-(void)viewDidLoad{[super viewDidLoad];[self paint];}
-(void)paint{
 for(UIView *v in self.view.subviews)[v removeFromSuperview];
 UIButton *out=[[UIButton alloc]initWithFrame:self.view.bounds];out.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;[out addTarget:self action:@selector(outside) forControlEvents:UIControlEventTouchUpInside];[self.view addSubview:out];
 NSCalendar *c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierGregorian];NSDate *now=[c startOfDayForDate:NSDate.date];NSDateFormatter *f=[NSDateFormatter new];f.locale=[NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];f.calendar=c;f.dateFormat=@"yyyy-MM-dd";NSString *today=[f stringFromDate:now];
 self.month=[c dateFromComponents:[c components:NSCalendarUnitYear|NSCalendarUnitMonth fromDate:self.month?:now]];
 NSInteger start=([c component:NSCalendarUnitWeekday fromDate:self.month]+5)%7,n=[c rangeOfUnit:NSCalendarUnitDay inUnit:NSCalendarUnitMonth forDate:self.month].length;
 CGFloat w=MIN(192,UIScreen.mainScreen.bounds.size.width*.51),cw=w/7,h=44*((start+n+6)/7)+103;
 UIView *box=[[UIView alloc]initWithFrame:CGRectMake(8,54,w,h)];box.layer.cornerRadius=15;box.backgroundColor=UIColor.secondarySystemBackgroundColor;box.layer.shadowOpacity=.22;box.layer.shadowRadius=12;box.layer.shadowOffset=CGSizeMake(0,4);[self.view addSubview:box];
 label(box,CGRectMake(25,4,w-92,30),[[f stringFromDate:self.month] substringToIndex:7],14);
 for(int i=0;i<3;i++){UIButton *b=[UIButton buttonWithType:UIButtonTypeSystem];b.frame=CGRectMake(i==0?0:i==1?w-67:w-40,1,i==2?40:26,36);b.tag=i==0?-1:i==1?1:0;[b setTitle:@[@"‹",@"›",@"今天"][i] forState:UIControlStateNormal];b.titleLabel.font=[UIFont systemFontOfSize:i==2?12:22];[b addTarget:self action:@selector(move:) forControlEvents:UIControlEventTouchUpInside];[box addSubview:b];}
 for(int i=0;i<7;i++)label(box,CGRectMake(cw*i,36,cw,16),[@"一二三四五六日" substringWithRange:NSMakeRange(i,1)],10).textColor=i>4?UIColor.systemOrangeColor:UIColor.secondaryLabelColor;
 NSMutableDictionary *map=[NSMutableDictionary dictionary];NSDictionary *target=nil;BOOL pinned=NO;
 for(NSDictionary *e in state[@"items"]){NSString *k=e[@"date"];BOOL pin=[e[@"id"] isEqual:state[@"pin"]];NSMutableArray *list=map[k];if(!list)map[k]=list=[NSMutableArray array];[list insertObject:e[@"name"] atIndex:pin?0:list.count];if([k compare:today]!=NSOrderedAscending&&(pin||(!pinned&&(!target||[k compare:target[@"date"]]==NSOrderedAscending)))){target=e;pinned=pin;}}
 for(int i=0;i<n;i++){
 NSDate *date=[c dateByAddingUnit:NSCalendarUnitDay value:i toDate:self.month options:0];NSString *k=[f stringFromDate:date];NSArray *names=map[k];BOOL t=[today isEqual:k];UIButton *b=[[UIButton alloc]initWithFrame:CGRectMake((i+start)%7*cw,52+(i+start)/7*44,cw,44)];[box addSubview:b];
 if(t||names.count){UIView *bg=[[UIView alloc]initWithFrame:CGRectMake((cw-23)/2,7,23,30)];bg.userInteractionEnabled=NO;bg.backgroundColor=t?UIColor.systemBlueColor:UIColor.systemOrangeColor;bg.layer.cornerRadius=6;[b addSubview:bg];}
 UILabel *day=label(b,CGRectMake(0,8,cw,15),@(i+1).stringValue,12);NSString *ln=lunar(date);UILabel *hint=label(b,CGRectMake(.3,23,cw-.6,12),names.firstObject?:ln,8);hint.textColor=UIColor.secondaryLabelColor;if(t||names.count){day.textColor=UIColor.whiteColor;hint.textColor=UIColor.whiteColor;}
 b.accessibilityLabel=[NSString stringWithFormat:@"%@ · %@ %@",k,ln,[names componentsJoinedByString:@"、"]?:@""];[b addTarget:self action:@selector(selectDay:) forControlEvents:UIControlEventTouchUpInside];}
 NSString *summary=@"暂无即将到来的日期";NSDate *end=target?[f dateFromString:target[@"date"]]:nil;if(end){NSInteger days=[c components:NSCalendarUnitDay fromDate:now toDate:end options:0].day;summary=[NSString stringWithFormat:@"%@ · %@",target[@"name"],days?[NSString stringWithFormat:@"还有 %ld 天",(long)days]:@"就是今天"];}
 label(box,CGRectMake(6,h-49,w-12,22),summary,12).textColor=UIColor.systemOrangeColor;
 self.detail=label(box,CGRectMake(5,h-28,w-10,25),[map[today] componentsJoinedByString:@"、"]?:@"轻点日期查看详情",10);self.detail.numberOfLines=2;
}
@end
