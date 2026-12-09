#import "ReccieView.h"

@interface TreePoint: NSObject
@property (assign, nonatomic) NSInteger row;
@property (assign, nonatomic) NSInteger column;
@end // TreePoint

@implementation TreePoint
+ (TreePoint *) point: (NSInteger) row  column: (NSInteger) column {
    TreePoint *point = TreePoint.new;
    point.row = row;
    point.column = column;

    return point;
} // point! squirrel!

@end // TreePoint

unsigned char grid[150][150];


@interface ReccieView ()
@property (copy, nonatomic) NSMutableArray<TreePoint *> *points;
@property (assign, nonatomic) NSInteger order;

@end // ReccieView


@implementation ReccieView

- (void) inhaleSampleData {
    _points = NSMutableArray.new;

    NSURL *url = [NSBundle.mainBundle URLForResource: @"day-3"
                                       withExtension: @"txt"];
    NSString *forest = [[NSString alloc] initWithContentsOfURL: url  encoding: NSUTF8StringEncoding  error: NULL];

    NSArray<NSString *> *rows = [forest componentsSeparatedByString: @"\n"];

    self.order = rows[0].length;

    NSInteger r = 0, c = 0;
    
    for (NSString *row in rows) {
        c = 0;
        for (NSInteger i = 0; i < self.order; i++) {
            if ([row characterAtIndex: i] == '#') {
                grid[r][c] = 1;
                TreePoint *point = [TreePoint point: r  column: c];
                [self.points addObject: point];
            }
            c++;
        }
        r++;
    }

    NSLog(@"found %ld points", (long) self.points.count);
} // inhaleSampleData


- (instancetype) initWithCoder: (NSCoder *) c0der {
    if (self = [super initWithCoder: c0der]) {
        [self inhaleSampleData];
    }
    return self;

} // initWithCoder


- (void) drawRect: (CGRect) rect {
    [[NSColor whiteColor] set];
    NSRectFill(self.bounds);

    [[NSColor blackColor] set];
    NSFrameRect(self.bounds);

} // drawRect

@end // ReccieView
