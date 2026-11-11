#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>

@interface SenceTrack : NSObject

@property (nonatomic, copy) NSString *filePath;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *artist;
@property (nonatomic, copy) NSString *album;
@property (nonatomic, readonly) UIImage *artwork;

+ (instancetype)trackWithFilePath:(NSString *)filePath;

@end
