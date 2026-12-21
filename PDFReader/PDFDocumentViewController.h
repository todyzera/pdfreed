#import <UIKit/UIKit.h>

@interface PDFDocumentViewController : UIViewController
@property (nonatomic, strong) NSURL *fileURL;
- (instancetype)initWithFileURL:(NSURL *)fileURL;
@end
