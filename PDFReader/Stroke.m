#import "Stroke.h"

@implementation Stroke

- (instancetype)init {
    self = [super init];
    if (self) {
        _points = [NSMutableArray array];
        _color = [UIColor redColor];
        _width = 3.0;
        _eraser = NO;
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _points = [[coder decodeObjectForKey:@"points"] mutableCopy] ?: [NSMutableArray array];
        CGFloat r = [coder decodeFloatForKey:@"r"];
        CGFloat g = [coder decodeFloatForKey:@"g"];
        CGFloat b = [coder decodeFloatForKey:@"b"];
        CGFloat a = [coder decodeFloatForKey:@"a"];
        _color = [UIColor colorWithRed:r green:g blue:b alpha:a];
        _width = [coder decodeFloatForKey:@"width"];
        _eraser = [coder decodeBoolForKey:@"eraser"];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.points forKey:@"points"];
    CGFloat r=0,g=0,b=0,a=0;
    [self.color getRed:&r green:&g blue:&b alpha:&a];
    [coder encodeFloat:r forKey:@"r"];
    [coder encodeFloat:g forKey:@"g"];
    [coder encodeFloat:b forKey:@"b"];
    [coder encodeFloat:a forKey:@"a"];
    [coder encodeFloat:self.width forKey:@"width"];
    [coder encodeBool:self.eraser forKey:@"eraser"];
}

@end
