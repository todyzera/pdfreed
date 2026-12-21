#import <UIKit/UIKit.h>
#import "Stroke.h"

@class DrawingOverlayView;
@protocol DrawingOverlayViewDelegate <NSObject>
- (void)drawingOverlayDidChange:(DrawingOverlayView *)overlay;
@end

@interface DrawingOverlayView : UIView
@property (nonatomic, weak) id<DrawingOverlayViewDelegate> delegate;
@property (nonatomic, strong) NSMutableArray<Stroke *> *strokes;
@property (nonatomic, strong) UIColor *strokeColor;
@property (nonatomic, assign) CGFloat strokeWidth;
@property (nonatomic, assign) BOOL eraser;
@property (nonatomic, assign) BOOL penOnly; // palm rejection: only stylus draws
@property (nonatomic, strong) Stroke *currentStroke;
- (void)undo;
- (void)clear;
- (BOOL)hasStrokes;
@end
