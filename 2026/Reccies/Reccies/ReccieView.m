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

- (BOOL) isFlipped {
    return (YES);
} // isFlippaDaBits


- (void) inhaleSampleData {
    _points = NSMutableArray.new;

    NSURL *url = [NSBundle.mainBundle URLForResource: @"day-3"
                                       withExtension: @"txt"];
    NSString *forest = [[NSString alloc] initWithContentsOfURL: url  encoding: NSUTF8StringEncoding  error: NULL];

    NSArray<NSString *> *rows = [forest componentsSeparatedByString: @"\n"];

    self.order = rows[0].length;

    NSInteger r = 0, c = 0;
    
    for (NSString *row in rows) {
        if (row.length == 0) break;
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

- (void) drawGrid {
    CGFloat min = MIN(self.bounds.size.width, self.bounds.size.height);
    CGFloat span = min / self.order;

    NSColor.lightGrayColor.set;
    for (NSInteger i = 0; i <= self.order; i++) {
        [NSBezierPath strokeLineFromPoint: CGPointMake(0, i * span)
                                  toPoint: CGPointMake(min, i * span)];
        [NSBezierPath strokeLineFromPoint: CGPointMake(i * span, 0)
                                  toPoint: CGPointMake(i * span, min)];
    }

} // drawGrid


- (CGRect) treeRectForRow: (NSInteger) row  column: (NSInteger) column {
    CGFloat min = MIN(self.bounds.size.width, self.bounds.size.height);
    CGFloat span = min / self.order;

    CGRect rect = CGRectMake(column * span, row * span, span, span); // span span baked beans span span span and span
    
    return rect;
} // treeRectForRow


- (void) drawTrees {
    NSColor.greenColor.set;

    for (TreePoint *point in self.points) {
        CGRect rect = [self treeRectForRow: point.row  column: point.column];
        NSRectFill(rect);
    }

} // drawTrees


- (void) drawRect: (CGRect) rect {
    [[NSColor whiteColor] set];
    NSRectFill(self.bounds);
    
    [self drawGrid];
    [self drawTrees];
    
    [[NSColor blackColor] set];
    NSFrameRect(self.bounds);

} // drawRect

@end // ReccieView
