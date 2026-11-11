#import "HoshinoControls.h"
#import <QuartzCore/QuartzCore.h>

@implementation HoshinoIconButton
- (id)initWithFrame:(CGRect)frame { if ((self=[super initWithFrame:frame])) { self.backgroundColor=[UIColor clearColor]; self.inkColor=[UIColor whiteColor]; } return self; }
- (void)setSymbol:(NSString *)symbol { _symbol=[symbol copy]; [self setNeedsDisplay]; }
- (void)setFilled:(BOOL)filled { _filled=filled; [self setNeedsDisplay]; }
- (void)drawRect:(CGRect)rect {
    CGContextRef c=UIGraphicsGetCurrentContext(); CGFloat w=rect.size.width,h=rect.size.height,cx=w/2,cy=h/2;
    if (self.filled) { CGContextSetFillColorWithColor(c,[UIColor colorWithRed:.78 green:.80 blue:1 alpha:1].CGColor); CGContextFillEllipseInRect(c,CGRectInset(rect,1,1)); }
    UIColor *ink=self.filled?[UIColor colorWithRed:.07 green:.09 blue:.18 alpha:1]:self.inkColor;
    CGContextSetFillColorWithColor(c,ink.CGColor); CGContextSetStrokeColorWithColor(c,ink.CGColor); CGContextSetLineWidth(c,2.3); CGContextSetLineCap(c,kCGLineCapRound);
    if ([self.symbol isEqualToString:@"menu"]) { for (int i=-1;i<=1;i++) { CGContextMoveToPoint(c,cx-10,cy+i*6); CGContextAddLineToPoint(c,cx+10,cy+i*6); CGContextStrokePath(c); } }
    else if ([self.symbol isEqualToString:@"pause"]) { CGContextFillRect(c,CGRectMake(cx-7,cy-9,5,18)); CGContextFillRect(c,CGRectMake(cx+2,cy-9,5,18)); }
    else if ([self.symbol isEqualToString:@"play"]) { CGContextMoveToPoint(c,cx-6,cy-10); CGContextAddLineToPoint(c,cx+10,cy); CGContextAddLineToPoint(c,cx-6,cy+10); CGContextClosePath(c); CGContextFillPath(c); }
    else if ([self.symbol isEqualToString:@"next"] || [self.symbol isEqualToString:@"previous"]) {
        BOOL next=[self.symbol isEqualToString:@"next"]; CGFloat d=next?1:-1;
        CGContextMoveToPoint(c,cx-8*d,cy-8); CGContextAddLineToPoint(c,cx+3*d,cy); CGContextAddLineToPoint(c,cx-8*d,cy+8); CGContextClosePath(c); CGContextFillPath(c);
        CGContextFillRect(c,CGRectMake(cx+(next?6:-8),cy-8,2,16));
    }
    else if ([self.symbol isEqualToString:@"folder"]) { CGContextStrokeRect(c,CGRectMake(cx-11,cy-5,22,15)); CGContextFillRect(c,CGRectMake(cx-10,cy-9,9,4)); }
}
@end

@implementation HoshinoSlider
- (id)initWithFrame:(CGRect)frame { if ((self=[super initWithFrame:frame])) { self.backgroundColor=[UIColor clearColor]; self.accentColor=[UIColor colorWithRed:.78 green:.80 blue:1 alpha:1]; } return self; }
- (void)setValue:(float)value { _value=MAX(0,MIN(1,value)); [self setNeedsDisplay]; }
- (void)drawRect:(CGRect)rect {
    CGContextRef c=UIGraphicsGetCurrentContext(); CGFloat y=rect.size.height/2, left=7, width=rect.size.width-14, x=left+width*self.value;
    CGContextSetLineCap(c,kCGLineCapRound); CGContextSetLineWidth(c,3);
    CGContextSetStrokeColorWithColor(c,[UIColor colorWithRed:.25 green:.28 blue:.39 alpha:1].CGColor); CGContextMoveToPoint(c,left,y); CGContextAddLineToPoint(c,left+width,y); CGContextStrokePath(c);
    CGContextSetStrokeColorWithColor(c,self.accentColor.CGColor); CGContextMoveToPoint(c,left,y); CGContextAddLineToPoint(c,x,y); CGContextStrokePath(c);
    CGContextSetFillColorWithColor(c,[UIColor whiteColor].CGColor); CGContextFillEllipseInRect(c,CGRectMake(x-5,y-5,10,10));
}
- (void)updateWithTouch:(UITouch *)touch { CGPoint p=[touch locationInView:self]; self.value=(p.x-7)/(self.bounds.size.width-14); [self sendActionsForControlEvents:UIControlEventValueChanged]; }
- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event { [self updateWithTouch:touch]; return YES; }
- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event { [self updateWithTouch:touch]; return YES; }
@end

@implementation HoshinoCover
- (id)initWithFrame:(CGRect)frame { if ((self=[super initWithFrame:frame])) { self.backgroundColor=[UIColor clearColor]; self.layer.cornerRadius=12; self.clipsToBounds=YES; self.layer.borderWidth=1; self.layer.borderColor=[UIColor colorWithWhite:1 alpha:.16].CGColor; } return self; }
- (void)setImage:(UIImage *)image { _image=image; [self setNeedsDisplay]; }
- (void)setVariation:(NSInteger)variation { _variation=variation; [self setNeedsDisplay]; }
- (void)drawRect:(CGRect)rect {
    CGContextRef c=UIGraphicsGetCurrentContext();
    if (self.image) { [self.image drawInRect:rect]; return; }
    CGFloat w=rect.size.width,h=rect.size.height;
    UIColor *base=self.variation==1?[UIColor colorWithRed:.24 green:.27 blue:.44 alpha:1]:self.variation==2?[UIColor colorWithRed:.20 green:.30 blue:.39 alpha:1]:[UIColor colorWithRed:.18 green:.20 blue:.34 alpha:1];
    CGContextSetFillColorWithColor(c,base.CGColor); CGContextFillRect(c,rect);
    CGContextSetStrokeColorWithColor(c,[UIColor colorWithRed:.72 green:.74 blue:.95 alpha:.50].CGColor); CGContextSetLineWidth(c,1);
    for (int i=0;i<3;i++) CGContextStrokeEllipseInRect(c,CGRectMake(w*(.15+i*.09),h*(.15+i*.09),w*(.70-i*.18),h*(.70-i*.18)));
    CGContextSetFillColorWithColor(c,[UIColor colorWithRed:.96 green:.82 blue:.78 alpha:1].CGColor); CGContextFillEllipseInRect(c,CGRectMake(w*.64,h*.20,w*.12,w*.12));
    CGContextSetFillColorWithColor(c,[UIColor colorWithWhite:1 alpha:.90].CGColor);
    NSString *letter=@"H"; UIFont *font=[UIFont fontWithName:@"HelveticaNeue-UltraLight" size:w*.35]; if(!font)font=[UIFont systemFontOfSize:w*.35];
    CGSize size=[letter sizeWithFont:font]; [letter drawAtPoint:CGPointMake((w-size.width)/2,(h-size.height)/2+4) withFont:font];
}
@end
