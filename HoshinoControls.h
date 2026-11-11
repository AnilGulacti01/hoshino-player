#import <UIKit/UIKit.h>

@interface HoshinoIconButton : UIControl
@property (nonatomic, copy) NSString *symbol;
@property (nonatomic, strong) UIColor *inkColor;
@property (nonatomic, assign) BOOL filled;
@end

@interface HoshinoSlider : UIControl
@property (nonatomic, assign) float value;
@property (nonatomic, strong) UIColor *accentColor;
@end

@interface HoshinoCover : UIView
@property (nonatomic, strong) UIImage *image;
@property (nonatomic, assign) NSInteger variation;
@end
