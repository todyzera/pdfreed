#import "DrawingOverlayView.h"

@implementation DrawingOverlayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        self.multipleTouchEnabled = NO;
        self.userInteractionEnabled = YES;
        _strokes = [NSMutableArray array];
        _strokeColor = [UIColor redColor];
        _strokeWidth = 3.0;
        _eraser = NO;
        _penOnly = YES;
    }
    return self;
}

- (BOOL)shouldAcceptTouch:(UITouch *)touch {
    if (@available(iOS 9.1, *)) {
        if (touch.type == UITouchTypeStylus) return YES;
        if (self.penOnly) return NO;
    } else {
        if (self.penOnly) {
            // iOS < 9.1: sem tipo stylus. Melhor não bloquear tudo.
            return YES;
        }
    }

    // Heurística anti-palma para canetas capacitivas/dedo: rejeita toques grandes.
    // Não é perfeita (caneta capacitiva comum = toque pequeno, igual dedo).
    if (touch.majorRadius > 60.0) {
        return NO;
    }
    return YES;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    if (![self shouldAcceptTouch:touch]) return;
    CGPoint p = [touch locationInView:self];
    self.currentStroke = [[Stroke alloc] init];
    self.currentStroke.color = self.eraser ? [UIColor clearColor] : self.strokeColor;
    self.currentStroke.width = self.strokeWidth;
    self.currentStroke.eraser = self.eraser;
    [self.currentStroke.points addObject:[NSValue valueWithCGPoint:p]];
    [self.strokes addObject:self.currentStroke];
    [self setNeedsDisplay];
}

- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    if (![self shouldAcceptTouch:touch] || !self.currentStroke) return;
    CGPoint p = [touch locationInView:self];
    CGPoint last = [self.currentStroke.points.lastObject CGPointValue];
    if (hypot(p.x - last.x, p.y - last.y) < 1.0) return;
    [self.currentStroke.points addObject:[NSValue valueWithCGPoint:p]];
    [self setNeedsDisplay];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    UITouch *touch = [touches anyObject];
    if (!self.currentStroke) return;
    if ([self shouldAcceptTouch:touch]) {
        CGPoint p = [touch locationInView:self];
        [self.currentStroke.points addObject:[NSValue valueWithCGPoint:p]];
    }
    self.currentStroke = nil;
    [self setNeedsDisplay];
    if ([self.delegate respondsToSelector:@selector(drawingOverlayDidChange:)]) {
        [self.delegate drawingOverlayDidChange:self];
    }
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if (self.currentStroke) {
        [self.strokes removeObject:self.currentStroke];
        self.currentStroke = nil;
        [self setNeedsDisplay];
    }
}

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!ctx) return;
    for (Stroke *stroke in self.strokes) {
        if (stroke.points.count < 1) continue;
        CGContextSaveGState(ctx);
        if (stroke.eraser) {
            CGContextSetBlendMode(ctx, kCGBlendModeClear);
            CGContextSetStrokeColorWithColor(ctx, [UIColor clearColor].CGColor);
        } else {
            CGContextSetBlendMode(ctx, kCGBlendModeNormal);
            CGContextSetStrokeColorWithColor(ctx, stroke.color.CGColor);
        }
        CGContextSetLineWidth(ctx, stroke.width);
        CGContextSetLineCap(ctx, kCGLineCapRound);
        CGContextSetLineJoin(ctx, kCGLineJoinRound);
        CGPoint first = [stroke.points.firstObject CGPointValue];
        CGContextBeginPath(ctx);
        CGContextMoveToPoint(ctx, first.x, first.y);
        if (stroke.points.count == 1) {
            CGContextAddLineToPoint(ctx, first.x + 0.1, first.y + 0.1);
        } else {
            for (NSUInteger i = 1; i < stroke.points.count; i++) {
                CGPoint p = [stroke.points[i] CGPointValue];
                CGContextAddLineToPoint(ctx, p.x, p.y);
            }
        }
        CGContextStrokePath(ctx);
        CGContextRestoreGState(ctx);
    }
}

- (void)undo {
    if (self.strokes.count == 0) return;
    [self.strokes removeLastObject];
    [self setNeedsDisplay];
    if ([self.delegate respondsToSelector:@selector(drawingOverlayDidChange:)]) {
        [self.delegate drawingOverlayDidChange:self];
    }
}

- (void)clear {
    [self.strokes removeAllObjects];
    [self setNeedsDisplay];
    if ([self.delegate respondsToSelector:@selector(drawingOverlayDidChange:)]) {
        [self.delegate drawingOverlayDidChange:self];
    }
}

- (BOOL)hasStrokes {
    return self.strokes.count > 0;
}

@end
