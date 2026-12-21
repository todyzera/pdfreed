#import "PDFListViewController.h"
#import "PDFDocumentViewController.h"

@interface PDFListViewController ()
@property (nonatomic, strong) NSArray<NSURL *> *pdfs;
@end

@implementation PDFListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"PDFs";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(reloadFiles)];
    UIBarButtonItem *help = [[UIBarButtonItem alloc] initWithTitle:@"Ajuda" style:UIBarButtonItemStylePlain target:self action:@selector(showHelp)];
    self.navigationItem.leftBarButtonItem = help;
    self.tableView.rowHeight = 52.0;
    [self reloadFiles];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reloadFiles];
}

- (NSURL *)documentsDirectory {
    return [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] firstObject];
}

- (void)reloadFiles {
    NSURL *dir = [self documentsDirectory];
    NSArray *keys = @[NSURLNameKey, NSURLIsDirectoryKey];
    NSArray *items = [[NSFileManager defaultManager] contentsOfDirectoryAtURL:dir includingPropertiesForKeys:keys options:NSDirectoryEnumerationSkipsHiddenFiles error:nil];
    NSMutableArray *pdfs = [NSMutableArray array];
    for (NSURL *url in items) {
        if ([[url.pathExtension lowercaseString] isEqualToString:@"pdf"]) {
            [pdfs addObject:url];
        }
    }
    [pdfs sortUsingComparator:^NSComparisonResult(NSURL *a, NSURL *b) {
        return [[a lastPathComponent] localizedCaseInsensitiveCompare:[b lastPathComponent]];
    }];
    self.pdfs = pdfs;
    [self.tableView reloadData];

    if (self.pdfs.count == 0) {
        UILabel *empty = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 240)];
        empty.text = @"Nenhum PDF.\n\nConecte o iPad no PC e envie PDFs\npor 3uTools/iTunes > Compartilhamento de Arquivos > PDFReader.\n\nDepois toque em Atualizar.";
        empty.textAlignment = NSTextAlignmentCenter;
        empty.numberOfLines = 0;
        empty.textColor = [UIColor grayColor];
        empty.font = [UIFont systemFontOfSize:16.0];
        self.tableView.backgroundView = empty;
    } else {
        self.tableView.backgroundView = nil;
    }
}

- (void)showHelp {
    NSString *msg = @"• PDFs: coloque em Documents via 3uTools/iTunes (File Sharing).\n"
                    @"• Abrir PDF: toque na lista.\n"
                    @"• Navegar: modo padrão (rolar/zoom).\n"
                    @"• Anotar: escolha Caneta / Marca-texto / Borracha na barra inferior.\n"
                    @"• Só caneta: ON = rejeita palma/dedo; aceita só stylus (UITouchTypeStylus). OFF = aceita dedo.\n"
                    @"• Desfazer/Limpar disponíveis.\n"
                    @"• Anotações salvas localmente por PDF.";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Ajuda" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

#pragma mark - Table

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.pdfs.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"PDFCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    NSURL *url = self.pdfs[indexPath.row];
    cell.textLabel.text = [url lastPathComponent];
    NSNumber *size = nil;
    [url getResourceValue:&size forKey:NSURLFileSizeKey error:nil];
    if (size) {
        double mb = [size doubleValue] / (1024.0 * 1024.0);
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%.2f MB", mb];
    } else {
        cell.detailTextLabel.text = @"PDF";
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSURL *url = self.pdfs[indexPath.row];
    PDFDocumentViewController *vc = [[PDFDocumentViewController alloc] initWithFileURL:url];
    [self.navigationController pushViewController:vc animated:YES];
}

@end
