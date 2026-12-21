#import "PDFDocumentViewController.h"
#import "DrawingOverlayView.h"
#import <WebKit/WebKit.h>

@interface PDFDocumentViewController () <DrawingOverlayViewDelegate>
@property (nonatomic, strong) UIWebView *webView; // UIWebView for iOS 10 compatibility
@property (nonatomic, strong) DrawingOverlayView *overlay;
@property (nonatomic, strong) UISegmentedControl *toolControl;
@property (nonatomic, strong) UIBarButtonItem *undoItem;
@property (nonatomic, strong) UIBarButtonItem *penOnlyItem;
@property (nonatomic, assign) BOOL penOnly;
@end

@implementation PDFDocumentViewController

- (instancetype)initWithFileURL:(NSURL *)fileURL {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _fileURL = fileURL;
        _penOnly = YES;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = [self.fileURL lastPathComponent] ?: @"PDF";

    self.webView = [[UIWebView alloc] initWithFrame:self.view.bounds];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.webView.scalesPageToFit = YES;
    self.webView.scrollView.bouncesZoom = YES;
    [self.view addSubview:self.webView];

    self.overlay = [[DrawingOverlayView alloc] initWithFrame:self.view.bounds];
    self.overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.overlay.delegate = self;
    self.overlay.penOnly = self.penOnly;
    self.overlay.userInteractionEnabled = NO; // default: navegar
    [self.view addSubview:self.overlay];

    [self setupToolbar];
    [self loadPDF];
    [self loadAnnotations];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.webView.frame = self.view.bounds;
    self.overlay.frame = self.view.bounds;
}

- (void)setupToolbar {
    self.toolControl = [[UISegmentedControl alloc] initWithItems:@[@"Navegar", @"Caneta", @"Marca-texto", @"Borracha"]];
    self.toolControl.selectedSegmentIndex = 0;
    [self.toolControl addTarget:self action:@selector(toolChanged:) forControlEvents:UIControlEventValueChanged];

    UIBarButtonItem *toolItem = [[UIBarButtonItem alloc] initWithCustomView:self.toolControl];
    self.undoItem = [[UIBarButtonItem alloc] initWithTitle:@"Desfazer" style:UIBarButtonItemStylePlain target:self action:@selector(undo)];
    UIBarButtonItem *clearItem = [[UIBarButtonItem alloc] initWithTitle:@"Limpar" style:UIBarButtonItemStylePlain target:self action:@selector(clearAll)];
    self.penOnlyItem = [[UIBarButtonItem alloc] initWithTitle:@"Só caneta: ON" style:UIBarButtonItemStylePlain target:self action:@selector(togglePenOnly)];
    UIBarButtonItem *flex = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    self.toolbarItems = @[self.penOnlyItem, flex, toolItem, flex, self.undoItem, clearItem];
    self.navigationController.toolbarHidden = NO;
    [self applyToolMode];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self saveAnnotations];
    self.navigationController.toolbarHidden = YES;
}

- (void)loadPDF {
    if (!self.fileURL) return;
    NSData *data = [NSData dataWithContentsOfURL:self.fileURL];
    if (data) {
        [self.webView loadData:data MIMEType:@"application/pdf" textEncodingName:@"utf-8" baseURL:[self.fileURL URLByDeletingLastPathComponent]];
    } else {
        NSURLRequest *req = [NSURLRequest requestWithURL:self.fileURL];
        [self.webView loadRequest:req];
    }
}

- (void)applyToolMode {
    NSInteger i = self.toolControl.selectedSegmentIndex;
    if (i == 0) {
        self.overlay.userInteractionEnabled = NO;
        self.webView.scrollView.scrollEnabled = YES;
        return;
    }
    self.overlay.userInteractionEnabled = YES;
    self.webView.scrollView.scrollEnabled = NO; // evita conflito ao desenhar
    switch (i) {
        case 1: // pen
            self.overlay.eraser = NO;
            self.overlay.strokeColor = [UIColor colorWithRed:0.85 green:0.1 blue:0.1 alpha:1.0];
            self.overlay.strokeWidth = 3.0;
            break;
        case 2: // highlighter
            self.overlay.eraser = NO;
            self.overlay.strokeColor = [UIColor colorWithRed:1.0 green:0.9 blue:0.0 alpha:0.35];
            self.overlay.strokeWidth = 18.0;
            break;
        case 3: // eraser
            self.overlay.eraser = YES;
            self.overlay.strokeWidth = 20.0;
            break;
        default:
            break;
    }
}

- (void)toolChanged:(UISegmentedControl *)seg {
    [self applyToolMode];
}

- (void)undo {
    [self.overlay undo];
    [self saveAnnotations];
}

- (void)clearAll {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Limpar anotações?" message:@"Remove todos os traços deste PDF." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancelar" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"Limpar" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [weakSelf.overlay clear];
        [weakSelf saveAnnotations];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)togglePenOnly {
    self.penOnly = !self.penOnly;
    self.overlay.penOnly = self.penOnly;
    self.penOnlyItem.title = self.penOnly ? @"Só caneta: ON" : @"Só caneta: OFF";
}

#pragma mark - Persistence

- (NSString *)annotationsPath {
    NSString *name = [[self.fileURL lastPathComponent] stringByDeletingPathExtension];
    if (!name) name = @"document";
    NSString *safe = [[name componentsSeparatedByCharactersInSet:[[NSCharacterSet alphanumericCharacterSet] invertedSet]] componentsJoinedByString:@"_"];
    NSString *dir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    NSString *annDir = [dir stringByAppendingPathComponent:@".annotations"];
    [[NSFileManager defaultManager] createDirectoryAtPath:annDir withIntermediateDirectories:YES attributes:nil error:nil];
    return [annDir stringByAppendingPathComponent:[safe stringByAppendingString:@".plist"]];
}

- (void)saveAnnotations {
    NSString *path = [self annotationsPath];
    if (!self.overlay.hasStrokes) {
        [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
        return;
    }
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self.overlay.strokes];
    if (data) {
        [data writeToFile:path atomically:YES];
    }
}

- (void)loadAnnotations {
    NSString *path = [self annotationsPath];
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) return;
    id obj = nil;
    @try {
        obj = [NSKeyedUnarchiver unarchiveObjectWithData:data];
    } @catch (__unused NSException *e) {
        obj = nil;
    }
    if ([obj isKindOfClass:[NSArray class]]) {
        self.overlay.strokes = [((NSArray *)obj) mutableCopy];
        [self.overlay setNeedsDisplay];
    }
}

#pragma mark - DrawingOverlayViewDelegate

- (void)drawingOverlayDidChange:(DrawingOverlayView *)overlay {
    [self saveAnnotations];
}

@end
