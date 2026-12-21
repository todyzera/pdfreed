#import <UIKit/UIKit.h>

@interface Stroke : NSObject <NSCoding>
@property (nonatomic, strong) NSMutableArray<NSValue *> *points; // CGPoint values
@property (nonatomic, strong) UIColor *color;
@property (nonatomic, assign) CGFloat width;
@property (nonatomic, assign) BOOL eraser;
@end
