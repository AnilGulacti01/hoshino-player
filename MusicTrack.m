#import "MusicTrack.h"
#import <AVFoundation/AVFoundation.h>

static NSUInteger HoshinoTagNumber(const unsigned char *p, BOOL syncSafe) {
    if (syncSafe) return ((NSUInteger)(p[0]&0x7f)<<21)|((NSUInteger)(p[1]&0x7f)<<14)|((NSUInteger)(p[2]&0x7f)<<7)|(p[3]&0x7f);
    return ((NSUInteger)p[0]<<24)|((NSUInteger)p[1]<<16)|((NSUInteger)p[2]<<8)|p[3];
}

static UIImage *HoshinoID3Artwork(NSString *path) {
    NSFileHandle *handle=[NSFileHandle fileHandleForReadingAtPath:path]; if (!handle) return nil;
    NSData *header=[handle readDataOfLength:10]; if (header.length!=10) { [handle closeFile]; return nil; }
    const unsigned char *h=header.bytes; if (memcmp(h,"ID3",3)!=0 || h[3]<3 || h[3]>4) { [handle closeFile]; return nil; }
    NSUInteger tagSize=HoshinoTagNumber(h+6,YES); if (!tagSize || tagSize>16*1024*1024) { [handle closeFile]; return nil; }
    NSData *tag=[handle readDataOfLength:tagSize]; [handle closeFile];
    const unsigned char *bytes=tag.bytes; NSUInteger length=tag.length,offset=0;
    if (h[5]&0x40) { if(length<4)return nil; NSUInteger extended=HoshinoTagNumber(bytes,h[3]==4); offset=(h[3]==4)?extended:extended+4; }
    while (offset+10<=length) {
        const unsigned char *frame=bytes+offset; if(!frame[0])break;
        NSUInteger size=HoshinoTagNumber(frame+4,h[3]==4); if(!size || size>length-offset-10)break;
        if(memcmp(frame,"APIC",4)==0) {
            const unsigned char *p=frame+10; NSUInteger cursor=0;
            if(size<5)break; int encoding=p[cursor++];
            while(cursor<size && p[cursor])cursor++; if(cursor>=size)break; cursor++;
            if(cursor>=size)break; cursor++; // picture type
            if(encoding==1 || encoding==2) {
                while(cursor+1<size && (p[cursor]!=0 || p[cursor+1]!=0))cursor+=2;
                if(cursor+1>=size)break; cursor+=2;
            } else { while(cursor<size && p[cursor])cursor++; if(cursor>=size)break; cursor++; }
            if(cursor>=size)break;
            NSData *image=[NSData dataWithBytes:p+cursor length:size-cursor];
            if(h[5]&0x80) {
                NSMutableData *clean=[NSMutableData dataWithCapacity:image.length]; const unsigned char *raw=image.bytes;
                for(NSUInteger i=0;i<image.length;i++){unsigned char b=raw[i];[clean appendBytes:&b length:1];if(b==0xff && i+1<image.length && raw[i+1]==0)i++;}
                image=clean;
            }
            return [UIImage imageWithData:image];
        }
        offset+=10+size;
    }
    return nil;
}

@implementation SenceTrack

- (UIImage *)artwork {
    static NSCache *cache=nil; if(!cache){cache=[[NSCache alloc] init];cache.countLimit=8;}
    UIImage *image=[cache objectForKey:self.filePath]; if(image)return image;
    image=HoshinoID3Artwork(self.filePath);
    if(!image) {
        AVURLAsset *asset=[AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:self.filePath] options:nil];
        for(AVMetadataItem *item in asset.commonMetadata)if([item.commonKey isEqualToString:AVMetadataCommonKeyArtwork] && [item.value isKindOfClass:[NSData class]]){image=[UIImage imageWithData:(NSData *)item.value];break;}
    }
    if(image)[cache setObject:image forKey:self.filePath]; return image;
}

+ (instancetype)trackWithFilePath:(NSString *)filePath {
    SenceTrack *track = [[SenceTrack alloc] init];
    track.filePath = filePath;
    track.title = [[filePath lastPathComponent] stringByDeletingPathExtension];
    track.artist = @"Bilinmeyen sanatçı";
    track.album = @"Bilinmeyen albüm";

    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:filePath] options:nil];
    for (AVMetadataItem *item in asset.commonMetadata) {
        NSString *key = item.commonKey;
        if ([key isEqualToString:AVMetadataCommonKeyTitle] && [item.value isKindOfClass:[NSString class]]) track.title = (NSString *)item.value;
        else if ([key isEqualToString:AVMetadataCommonKeyArtist] && [item.value isKindOfClass:[NSString class]]) track.artist = (NSString *)item.value;
        else if ([key isEqualToString:AVMetadataCommonKeyAlbumName] && [item.value isKindOfClass:[NSString class]]) track.album = (NSString *)item.value;
    }
    return track;
}

@end
