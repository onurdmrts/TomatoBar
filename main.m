#import <dispatch/dispatch.h>
#import <Cocoa/Cocoa.h>
#import <ServiceManagement/ServiceManagement.h>
#import <math.h>

#import <QuartzCore/QuartzCore.h>
#import <sys/sysctl.h>

// Use the original native framework linkage. Weak import permits screen-only use.
extern void DFRSystemModalShowsCloseBoxWhenFrontMost(BOOL show) __attribute__((weak_import));
static BOOL TBHardwareHasTouchBar(void) {
    char model[128] = {0};
    size_t size = sizeof(model);
    if (sysctlbyname("hw.model", model, &size, NULL, 0) != 0) return NO;
    NSString *name = [NSString stringWithUTF8String:model];
    return [@[@"MacBookPro13,2", @"MacBookPro13,3", @"MacBookPro14,2",
              @"MacBookPro14,3", @"MacBookPro15,1", @"MacBookPro15,2",
              @"MacBookPro15,3", @"MacBookPro15,4", @"MacBookPro16,1",
              @"MacBookPro16,2", @"MacBookPro16,3", @"MacBookPro16,4",
              @"MacBookPro17,1", @"Mac14,7"] containsObject:name];
}


@interface NSTouchBar (PrivateAPI)
+ (void)presentSystemModalTouchBar:(NSTouchBar *)bar
 placement:(long long)placement
 systemTrayItemIdentifier:(NSString *)identifier;
+ (void)dismissSystemModalTouchBar:(NSTouchBar *)bar;
@end

static NSColor *RGB(unsigned int c) {
    return [NSColor colorWithSRGBRed:((c>>16)&255)/255.0
        green:((c>>8)&255)/255.0
        blue:(c&255)/255.0 alpha:1];
}


static NSImage *MicroRetroImage(NSString *symbol) {
    NSImage *image = [NSImage
        imageWithSize:NSMakeSize(18,18)
        flipped:YES
        drawingHandler:^BOOL(NSRect rect) {

        [NSGraphicsContext saveGraphicsState];

        NSAffineTransform *transform =
            [NSAffineTransform transform];
        [transform scaleBy:18.0/32.0];
        [transform concat];

        [RGB(0xDEDBD4) setStroke];

        NSBezierPath *path = [NSBezierPath bezierPath];
        path.lineWidth = 1.8;
        path.lineCapStyle = NSLineCapStyleButt;
        path.lineJoinStyle = NSLineJoinStyleMiter;

        void (^M)(CGFloat,CGFloat) =
            ^(CGFloat x,CGFloat y) {
                [path moveToPoint:NSMakePoint(x,y)];
            };

        void (^L)(CGFloat,CGFloat) =
            ^(CGFloat x,CGFloat y) {
                [path lineToPoint:NSMakePoint(x,y)];
            };

        if ([symbol containsString:@"pause"]) {
            M(10,6); L(10,26);
            M(22,6); L(22,26);

        } else if ([symbol containsString:@"play"]) {
            M(9,5); L(26,16); L(9,27);
            [path closePath];

        } else if ([symbol containsString:@"arrow"]) {
            M(6,5); L(6,13); L(14,13);
            M(6,13); L(13,6); L(23,6);
            L(27,10); L(27,23);
            L(23,27); L(12,27);

        } else {
            M(5,12); L(23,12);
            L(23,23); L(5,23);
            [path closePath];

            M(23,14); L(28,14);
            L(28,20); L(23,20);

            M(3,27); L(27,27);
            M(10,4); L(10,8);
            M(17,3); L(17,7);
        }

        [path stroke];
        [NSGraphicsContext restoreGraphicsState];

        return YES;
    }];

    image.template = NO;
    return image;
}


// TomatoSportsPack
static void FXPixel(CGFloat x, CGFloat y,
                    CGFloat w, CGFloat h,
                    unsigned int color) {
    [RGB(color) setFill];
    NSRectFill(NSMakeRect(round(x),round(y),w,h));
}

static void FXBall(CGFloat x, CGFloat y,
                   unsigned int color) {
    FXPixel(x+1,y,4,6,color);
    FXPixel(x,y+1,6,4,color);
}

static void FXHeart(CGFloat x, CGFloat y) {
    FXPixel(x,y,2,2,0xFF7295);
    FXPixel(x+3,y,2,2,0xFF7295);
    FXPixel(x,y+2,5,1,0xFF7295);
    FXPixel(x+1,y+3,3,1,0xFF7295);
    FXPixel(x+2,y+4,1,1,0xFF7295);
}


// TomatoGrandCelebration

static void PartySprite(
    CGFloat x, CGFloat y, CGFloat z,
    unsigned int color, BOOL flipped,
    BOOL hugging) {

    CGContextRef ctx =
        NSGraphicsContext.currentContext.CGContext;

    CGContextSaveGState(ctx);
    CGContextTranslateCTM(ctx, x, y);
    CGContextScaleCTM(ctx, z, flipped ? z : -z);
    CGContextSetShouldAntialias(ctx, false);

    // Tomato
    FXPixel(6,5,12,13,color);
    FXPixel(3,8,18,9,color);
    FXPixel(6,17,12,3,color);
    FXPixel(5,9,2,2,0xFFAB91);

    // Leaves
    FXPixel(10,1,3,6,0x78AC65);
    FXPixel(6,4,6,2,0x78AC65);
    FXPixel(13,4,5,3,0x78AC65);

    // Happy eyes
    FXPixel(7,10,3,1,0x382320);
    FXPixel(6,11,1,2,0x382320);
    FXPixel(10,11,1,2,0x382320);
    FXPixel(15,10,3,1,0x382320);
    FXPixel(14,11,1,2,0x382320);
    FXPixel(18,11,1,2,0x382320);

    // Smile
    FXPixel(9,14,6,3,0x382320);
    FXPixel(10,14,4,1,0xFFF0DB);

    if(hugging) {
        FXPixel(0,13,5,2,color);
        FXPixel(19,13,5,2,color);
    } else {
        FXPixel(1,8,3,2,color);
        FXPixel(20,8,3,2,color);
    }

    CGContextRestoreGState(ctx);
}

@interface TomatoView : NSView
// LifePlus2026
@property NSInteger lifeScene;
@property double lifeTime;
@property (copy) void (^lifeGesture)(NSInteger,CGFloat);
@property BOOL lifeDown, lifeMoved, lifeHeld, lifeDirect;
@property double lifeDownTime, lifeLastDirect, lifeLastRelease;
@property CGFloat lifeDownX;
@property NSUInteger lifeGestureToken, lifeTapToken;
- (void)lifeDraw:(NSInteger)scene time:(double)t;

@property NSInteger routineMode;
// SmoothDailyTransition
@property NSInteger previousRoutineMode;
@property NSInteger previousPose;
@property double previousRoutineElapsed;
@property double transitionStart;
@property (strong) NSTimer *transitionTimer;

- (void)beginRoutineTransition;
- (void)drawTomatoContent:(NSRect)dirtyRect;

@property double routineStart;
@property double routineElapsed;

@property BOOL adventureHidden;
@property BOOL fxActive;
@property NSInteger fxMode;
@property double fxT;
@property CGFloat fxShift;
@property CGFloat fxLift;
@property CGFloat bridgeOffset;
@property CGFloat bridgeLift;
@property BOOL motionFlip;
@property CGFloat spinAngle;
@property double lastTap;
@property (copy) void (^adventureTap)(void);
@property NSInteger pose;
@property NSInteger frameIndex;
@property double petUntil;
@end

@implementation TomatoView

- (void)lifeBegin:(CGFloat)x direct:(BOOL)direct {
    double now=NSProcessInfo.processInfo.systemUptime;
    if(direct){self.lifeLastDirect=now;self.lifeDirect=YES;}
    else if(self.lifeDirect || now-self.lifeLastDirect<0.45)return;
    if(self.lifeDown && !direct)return;
    self.lifeDown=YES;self.lifeMoved=NO;self.lifeHeld=NO;self.lifeDownX=x;self.lifeDownTime=now;
    NSUInteger token=++self.lifeGestureToken;
    __weak TomatoView *weak=self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(0.65*NSEC_PER_SEC)),dispatch_get_main_queue(),^{
        TomatoView *v=weak;
        if(!v || token!=v.lifeGestureToken || !v.lifeDown || v.lifeMoved)return;
        v.lifeHeld=YES;v.lifeTapToken++;v.lifeLastRelease=0;
        if(v.lifeGesture)v.lifeGesture(2,0);
    });
}
- (void)lifeMove:(CGFloat)x {
    if(!self.lifeDown || self.lifeHeld)return;
    CGFloat dx=x-self.lifeDownX;
    if(!self.lifeMoved && fabs(dx)<7)return;
    self.lifeMoved=YES;self.lifeTapToken++;self.lifeLastRelease=0;
    if(self.lifeGesture)self.lifeGesture(3,dx);
}
- (void)lifeFinish:(BOOL)cancelled {
    if(!self.lifeDown)return;
    self.lifeDown=NO;self.lifeGestureToken++;
    if(self.lifeMoved){if(self.lifeGesture)self.lifeGesture(4,0);return;}
    if(cancelled || self.lifeHeld)return;
    double now=NSProcessInfo.processInfo.systemUptime;
    if(self.lifeLastRelease>0 && now-self.lifeLastRelease<0.30){
        self.lifeLastRelease=0;self.lifeTapToken++;if(self.lifeGesture)self.lifeGesture(1,0);return;
    }
    self.lifeLastRelease=now;NSUInteger token=++self.lifeTapToken;
    __weak TomatoView *weak=self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,(int64_t)(0.30*NSEC_PER_SEC)),dispatch_get_main_queue(),^{
        TomatoView *v=weak;if(!v || v.lifeTapToken!=token)return;
        v.lifeLastRelease=0;if(v.lifeGesture)v.lifeGesture(0,0);else [v petTomato];
    });
}
- (void)touchesBeganWithEvent:(NSEvent *)event {
    NSTouch *touch=[event touchesMatchingPhase:NSTouchPhaseBegan inView:self].anyObject;
    if(touch)[self lifeBegin:[self convertPoint:[touch locationInView:self] toView:nil].x direct:YES];
}
- (void)touchesMovedWithEvent:(NSEvent *)event {
    NSTouch *touch=[event touchesMatchingPhase:NSTouchPhaseMoved inView:self].anyObject;
    if(touch)[self lifeMove:[self convertPoint:[touch locationInView:self] toView:nil].x];
}
- (void)touchesEndedWithEvent:(NSEvent *)event {self.lifeLastDirect=NSProcessInfo.processInfo.systemUptime;[self lifeFinish:NO];self.lifeDirect=NO;}
- (void)touchesCancelledWithEvent:(NSEvent *)event {self.lifeLastDirect=NSProcessInfo.processInfo.systemUptime;[self lifeFinish:YES];self.lifeDirect=NO;}
- (void)mouseDown:(NSEvent *)event {[self lifeBegin:event.locationInWindow.x direct:NO];}
- (void)mouseDragged:(NSEvent *)event {if(!self.lifeDirect)[self lifeMove:event.locationInWindow.x];}
- (void)mouseUp:(NSEvent *)event {if(!self.lifeDirect && NSProcessInfo.processInfo.systemUptime-self.lifeLastDirect>0.45)[self lifeFinish:NO];}

- (void)lifeDraw:(NSInteger)scene time:(double)t {
    CGContextRef ctx=NSGraphicsContext.currentContext.CGContext;
    CGContextSaveGState(ctx); CGContextSetShouldAntialias(ctx,false);
    CGFloat z=MIN(self.bounds.size.width/44.0,self.bounds.size.height/30.0);
    CGContextTranslateCTM(ctx,(self.bounds.size.width-44*z)/2,(self.bounds.size.height-30*z)/2);
    CGContextScaleCTM(ctx,z,z);
    void (^p)(CGFloat,CGFloat,CGFloat,CGFloat,unsigned int)=^(CGFloat x,CGFloat y,CGFloat w,CGFloat h,unsigned int c){
        if(w>0 && h>0) FXPixel(x,y,w,h,c);
    };
    CGFloat bob=round(sin(t*5));
    CGFloat ox=1, oy=3;
    if(scene==3) oy=2+bob;
    if(scene==8) { // bed
        p(1,16,39,11,0x55506A); p(2,15,12,5,0xD5C9B8); p(2,27,2,3,0x80756B); p(37,27,2,3,0x80756B);
        ox=1; oy=4;
    }
    if(scene==1 || scene==4) {p(1,16,22,11,0x554E63);p(0,15,4,13,0x81758A);p(3,26,23,2,0x3C3845);}
    if(scene==9) { // morning sun
        p(30,3,8,8,0xFFD37A);p(32,0,4,2,0xFFD37A);p(27,5,2,4,0xFFD37A);p(40,5,2,4,0xFFD37A);
    }
    p(ox+10,oy+2,3,5,0xE35D50);p(ox+6,oy+5,12,13,0xE35D50);
    p(ox+3,oy+8,18,9,0xE35D50);p(ox+6,oy+17,12,3,0xE35D50);
    p(ox+18,oy+7,3,10,0xC94E43);p(ox+5,oy+9,2,2,0xFFAB91);
    p(ox+10,oy+1,3,5,0x78AC65);p(ox+6,oy+4,6,2,0x78AC65);p(ox+13,oy+4,5,3,0x78AC65);p(ox+10,oy+6,3,3,0x78AC65);
    BOOL shut=scene==8 || fmod(t,4.3)<0.19;
    p(ox+7,oy+10,shut?4:2,shut?1:3,0x382320);p(ox+15,oy+10,shut?4:2,shut?1:3,0x382320);
    p(ox+10,oy+15,4,1,0x382320);
    switch(scene){
      case 1: { // gamer: game screen, controller, victory / defeat
        p(25,4,18,15,0xA09BA2);p(26,5,16,12,0x202E42);p(31,19,6,2,0x777777);
        p(28,7,12,1,0x637E96);p(28,14,12,2,0x53784E);
        p(29+fmod(t*5,9),10+bob,2,3,0xFFD778);p(38,8,2,4,0xD7696C);
        p(18,19,10,5,0xB5AEB9);p(19,20,3,1,0x45434B);p(20,19,1,3,0x45434B);p(25,20,1,1,0xE35D50);
        if(fmod(t,8)>5.8){p(ox+10,oy+15,4,3,0x382320);p(ox+11,oy+15,2,1,fmod(t,16)<8?0xFFF0DB:0xD98585);p(29,6,12,2,fmod(t,16)<8?0x80CE83:0xE35D50);}
        break;}
      case 2: { // chef: toss pancake, occasionally burn it
        p(7,1,11,4,0xEFE7D9);p(9,0,7,2,0xEFE7D9);p(22,22,21,5,0x65564D);p(26,19,13,3,0x777777);p(21,19,7,1,0xB2A195);
        double u=fmod(t,3.2)/3.2; CGFloat y=18-sin(M_PI*u)*12;
        p(30+sin(M_PI*u)*2,y,7,2,fmod(t,16)>12?0x594234:0xE6B36B);
        if(fmod(t,16)>12){p(33,5+bob,2,3,0x777777);p(36,2,3,2,0x555555);}
        p(22,17,6,2,0xE35D50);break;}
      case 3: { // gym: dumbbell, push-up phase and sweat
        if(fmod(t,8)<5){CGFloat y=18-fabs(sin(t*3))*9;p(22,y+2,17,2,0xA4A4A4);p(23,y,4,6,0x777777);p(36,y,4,6,0x777777);p(27,y+2,5,2,0xE35D50);}
        else {p(4,23,33,2,0x6B7380);p(12,20+bob,17,3,0xE35D50);p(27,19+bob,2,5,0xFFAB91);p(34,9+fmod(t*7,10),2,3,0x8CCCE7);}
        break;}
      case 4: { // cinema and popcorn
        p(25,3,18,16,0xA4A0A3);p(26,5,16,12,0x202D3B);p(27,6,14,1,0xA79C83);p(28+fmod(t*3,8),9,5,5,0xC5AD86);
        p(25,21,9,8,0xDDC8A4);p(26,22,2,7,0xD85D55);p(30,22,2,7,0xD85D55);
        for(int i=0;i<4;i++)p(25+i*2,19+(i%2),3,2,0xF5E6AE);
        p(21,19-fabs(sin(t*3))*4,5,2,0xFFAB91);break;}
      case 5: { // guitar
        p(19,19,11,9,0xC68C54);p(21,17,7,12,0xC68C54);p(23,20,3,3,0x563B2B);p(28,19,12,2,0xA97548);p(38,17,4,5,0xD0AA70);
        p(25,19+bob,6,1,0xE4C49B);p(24,22+bob,5,1,0xFFAB91);p(35,5+bob,1,6,0xD4A3DA);p(35,5+bob,4,1,0xD4A3DA);p(32,10+bob,4,2,0xD4A3DA);break;}
      case 6: { // fishing
        p(1,26,43,4,0x28495B);for(int i=0;i<5;i++)p(2+i*9+fmod(t*3,3),27,5,1,0x527A8B);
        p(22,18,2,3,0xFFAB91);p(24,16,4,2,0xB48B57);p(28,13,4,2,0xB48B57);p(32,10,4,2,0xB48B57);
        CGFloat y=fmod(t,6)>4?17-fabs(sin(t*3))*7:25; p(35,11,1,y-10,0xA0A6A8);p(34,y,3,2,0xE8C478);
        if(fmod(t,6)>4){p(31,y+1,7,3,0x88B5BF);p(38,y,2,5,0x88B5BF);p(32,y+2,1,1,0x333333);}break;}
      case 7: { // gardening: plant, water, bloom
        p(27,23,14,7,0xA47758);p(26,22,16,2,0xC79B74);p(28,22,12,1,0x584333);
        CGFloat h=3+MIN(13,fmod(t,10)*2);p(34,22-h,2,h,0x78AC65);p(30,23-h,4,2,0x78AC65);p(36,25-h,4,2,0x78AC65);
        if(h>11){p(32,18-h,6,5,0xE9919B);p(34,19-h,2,2,0xF3D778);}p(20,16,8,5,0x6C98AD);p(28,17,4,2,0x6C98AD);p(31,19+fmod(t*5,4),1,2,0x9DD3E6);break;}
      case 8: { // pajamas, bedtime lamp
        p(5,22,34,5,0x82779A);p(9,18,3,3,0xB6AFD2);p(15,18,3,3,0xB6AFD2);
        p(38,7,1,14,0x8B8377);p(34,4,9,4,fmod(t,12)<2?0xE8C478:0x4C4945);
        CGFloat y=3+fmod(t*3,5);p(26,y,5,1,0xAAA5B5);p(29,y+1,1,1,0xAAA5B5);p(28,y+2,1,1,0xAAA5B5);p(26,y+3,5,1,0xAAA5B5);break;}
      case 9: { // wake up and brew coffee
        p(26,14,12,11,0x777777);p(28,15,8,4,0x282828);p(29,20,6,6,0xD7C9B8);p(34,21,3,3,0xD7C9B8);p(31,19+fmod(t*5,3),1,1,0x79513A);break;}
      case 10: { // lunch
        p(23,24,20,2,0xAFA8A0);p(25,22,15,2,0xDAD0BF);p(28,19,10,3,0xD5A36B);p(29,18,8,1,0x78AC65);p(30,16,6,2,0xC67E4E);p(22,17-bob,8,2,0xFFAB91);break;}
      case 11: { // bored / yawns
        p(ox+10,oy+15,5,4,0x382320);p(ox+11,oy+17,3,1,0xD98585);for(int i=0;i<3;i++)if(fmod(t*2,4)>i)p(28+i*4,11,2,2,0x9B9495);break;}
      case 12: { // angry after repeated tapping
        p(ox+6,oy+8,4,1,0x382320);p(ox+15,oy+8,4,1,0x382320);p(ox+7,oy+9,3,1,0x382320);p(ox+15,oy+9,3,1,0x382320);
        p(ox+10,oy+16,4,1,0x382320);p(31,5+bob,2,9,0xFF7466);p(31,16,2,2,0xFF7466);break;}
    }
    CGContextRestoreGState(ctx);
}


- (void)petTomato {
    double now = NSProcessInfo.processInfo.systemUptime;
    if (now - self.lastTap < 0.12) return;
    self.lastTap = now;

    if (self.adventureTap) {
        self.adventureTap();
    } else {
        self.petUntil = now + 3;
        self.needsDisplay = YES;
    }
}



- (BOOL)acceptsFirstMouse:(NSEvent *)event {
    return YES;
}



- (BOOL)isFlipped { return YES; }


// TomatoDailyLife


// TomatoDJSession

- (void)drawDJSession:(double)t {
    CGContextRef ctx =
        NSGraphicsContext.currentContext.CGContext;

    CGContextSaveGState(ctx);
    CGContextSetShouldAntialias(ctx,false);

    CGFloat scale = MIN(
        self.bounds.size.width/44.0,
        self.bounds.size.height/30.0);

    CGContextTranslateCTM(ctx,
        (self.bounds.size.width-44*scale)/2,
        (self.bounds.size.height-30*scale)/2);

    CGContextScaleCTM(ctx,scale,scale);

    void (^px)(CGFloat,CGFloat,CGFloat,
                CGFloat,unsigned int) =
    ^(CGFloat x,CGFloat y,CGFloat w,
      CGFloat h,unsigned int c) {
        [RGB(c) setFill];
        NSRectFill(NSMakeRect(
            round(x),round(y),w,h));
    };

    CGFloat bob = round(sin(t*10));
    CGFloat sway = round(sin(t*5));

    // Tomato dancing behind the decks
    CGFloat ox=6+sway;
    CGFloat oy=bob;

    px(ox+10,oy+2,3,5,0xE35D50);
    px(ox+6,oy+5,12,13,0xE35D50);
    px(ox+3,oy+8,18,9,0xE35D50);
    px(ox+6,oy+17,12,3,0xE35D50);
    px(ox+18,oy+7,3,10,0xC94E43);
    px(ox+5,oy+9,2,2,0xFFAB91);

    // Green leaves
    px(ox+10,oy+1,3,5,0x78AC65);
    px(ox+6,oy+4,6,2,0x78AC65);
    px(ox+13,oy+4,5,3,0x78AC65);

    // Headphones
    px(ox+4,oy+5,2,8,0xAAAAAA);
    px(ox+18,oy+5,2,8,0xAAAAAA);
    px(ox+6,oy+3,12,2,0xBBBBBB);
    px(ox+2,oy+10,4,6,0x686868);
    px(ox+18,oy+10,4,6,0x686868);

    // Happy face
    px(ox+7,oy+11,2,2,0x382320);
    px(ox+15,oy+11,2,2,0x382320);
    px(ox+10,oy+15,5,2,0x382320);
    px(ox+11,oy+15,3,1,0xFFF0DB);

    // DJ desk
    px(1,20,42,9,0x3E3E42);
    px(1,20,42,1,0x777777);
    px(2,28,40,1,0x242428);

    // Two spinning vinyl records
    for(int i=0;i<2;i++) {
        CGFloat cx=i==0?9:34;
        CGFloat cy=24;

        px(cx-3,cy-4,6,9,0x171717);
        px(cx-4,cy-3,9,7,0x171717);
        px(cx-1,cy-1,3,3,0xC95C55);

        double angle=t*(i==0?7:9);

        px(cx+round(cos(angle)*3),
           cy+round(sin(angle)*3),
           1,1,0xDDDDDD);
    }

    // Central mixer and faders
    px(16,21,12,7,0x242428);

    for(int i=0;i<3;i++) {
        CGFloat x=18+i*4;

        px(x,22,1,5,0x777777);

        CGFloat fader=
            23+round(sin(t*4+i*2));

        px(x-1,fader,3,1,0xDDDDDD);
    }

    // Moving hands on decks
    CGFloat handX=9+sin(t*4)*3;
    px(handX,17,5,2,0xE35D50);
    px(handX,18,3,2,0xFFAB91);

    CGFloat handR=26+sin(t*3)*5;
    px(handR,17,5,2,0xE35D50);
    px(handR+2,18,3,2,0xFFAB91);

    // LED audio level meters
    for(int i=0;i<4;i++) {
        int level=(int)(2+
            sin(t*12+i)*2);

        for(int j=0;j<level;j++) {
            px(38+i,18-j*2,1,1,
               j>2?0xF07868:0x83C777);
        }
    }

    // Floating pixel music notes
    CGFloat ny=3+fmod(t*5,9);

    px(34,ny,1,6,0xD6A1D0);
    px(34,ny,4,1,0xD6A1D0);
    px(31,ny+5,4,2,0xD6A1D0);

    if(fmod(t,1.5)<0.8) {
        px(40,3,1,5,0xE8C478);
        px(37,7,4,2,0xE8C478);
    }

    CGContextRestoreGState(ctx);
}

- (void)drawDailyRoutine {
    if(self.routineMode==2){
        double phase=fmod(MAX(0,self.routineElapsed),88.0);
        if(phase>=32){NSInteger scene=1+(NSInteger)((phase-32)/8);[self lifeDraw:scene time:fmod(phase-32,8)+8*((NSInteger)(self.routineElapsed/88)%2)];return;}
    }

    // DJ session during coffee breaks.
    if (self.routineMode == 2) {
        double phase = fmod(
            MAX(0,self.routineElapsed),32.0);

        if (phase >= 24.0) {
            [self drawDJSession:phase-24.0];
            return;
        }
    }

    CGContextRef ctx =
        NSGraphicsContext.currentContext.CGContext;

    CGContextSaveGState(ctx);
    CGContextSetShouldAntialias(ctx, false);

    CGFloat scale = MIN(
        self.bounds.size.width/44.0,
        self.bounds.size.height/30.0);

    CGContextTranslateCTM(ctx,
        (self.bounds.size.width-44*scale)/2,
        (self.bounds.size.height-30*scale)/2);

    CGContextScaleCTM(ctx,scale,scale);

    BOOL study = self.routineMode == 1;

    double t = fmod(
        MAX(0,self.routineElapsed),
        study ? 30.0 : 24.0);

    NSInteger f = (NSInteger)(t*6);

    void (^px)(CGFloat,CGFloat,CGFloat,
                CGFloat,unsigned int) =
    ^(CGFloat x,CGFloat y,CGFloat w,
      CGFloat h,unsigned int c) {
        [RGB(c) setFill];
        NSRectFill(NSMakeRect(
            round(x),round(y),w,h));
    };

    BOOL lampOn = t>1.5 && t<27.5;
    BOOL reading = t<11;
    BOOL writing = t>=11 && t<19;
    BOOL typing = t>=19 && t<26;
    BOOL coffee = !study && t>=7 && t<12;
    BOOL scrolling = !study && t<19 && !coffee;

    if (study) {
        // Warm desk lamp illumination
        if (lampOn) {
            px(27,7,13,4,0x201B12);
            px(24,11,18,5,0x292216);
            px(21,16,22,7,0x30271A);
        }

        // Chair
        px(1,13,4,12,0x685544);
        px(2,24,12,2,0x957450);
        px(3,26,2,4,0x685544);

        // Lamp stand and shade
        px(38,6,2,16,0x969080);
        px(34,22,9,2,0x969080);
        px(30,2,10,2,0x857E70);
        px(28,4,13,4,
            lampOn?0xE8C478:0x55504A);

        if (lampOn)
            px(30,8,9,1,0xFFF0B0);

    } else {
        // Small sofa
        px(0,16,25,10,0x514B5B);
        px(2,15,21,5,0x696171);
        px(0,22,4,6,0x817585);
        px(23,22,4,6,0x817585);
        px(3,26,21,2,0x3B3543);
        px(5,28,2,2,0x49434C);
        px(21,28,2,2,0x49434C);
    }

    // Original pixel tomato
    CGFloat ox = 2;
    CGFloat oy = 2;

    px(ox+10,oy+2,3,5,0xE35D50);
    px(ox+6,oy+5,12,13,0xE35D50);
    px(ox+3,oy+8,18,9,0xE35D50);
    px(ox+6,oy+17,12,3,0xE35D50);
    px(ox+18,oy+7,3,10,0xC94E43);
    px(ox+5,oy+9,2,2,0xFFAB91);

    px(ox+10,oy+1,3,5,0x78AC65);
    px(ox+6,oy+4,6,2,0x78AC65);
    px(ox+13,oy+4,5,3,0x78AC65);
    px(ox+10,oy+6,3,3,0x78AC65);

    BOOL blink = f%29<2;

    if (blink) {
        px(ox+7,oy+12,3,1,0x382320);
        px(ox+15,oy+12,3,1,0x382320);
    } else {
        px(ox+7,oy+10,2,3,0x382320);
        px(ox+15,oy+10,2,3,0x382320);
    }

    px(ox+10,oy+15,4,1,0x382320);

    if (study) {
        // Wooden desk
        px(14,23,30,3,0x957450);
        px(16,26,2,4,0x685544);
        px(39,26,2,4,0x685544);
        px(14,23,30,1,0xC39C69);

        if (reading) {
            // Open book
            px(16,18,9,5,0xE5D6AA);
            px(26,18,9,5,0xF0E1B9);
            px(25,19,1,4,0x948467);
            px(18,19,5,1,0xA6987D);
            px(28,19,5,1,0xA6987D);
            px(18,21,5,1,0xA6987D);
            px(28,21,5,1,0xA6987D);

            // Turn a page occasionally
            if (f%32<5) {
                px(23,14,2,8,0xFFF0CC);
                px(21,15,2,5,0xE5D6AA);
            }

        } else if (writing) {
            // Notebook and moving pencil
            px(20,18,14,5,0xE8DDC4);

            for(int i=0;i<3;i++)
                px(22,19+i,8,0.7,0xA69C89);

            CGFloat pen = 24+sin(t*12)*4;

            px(pen,13,2,7,0xD3A85C);
            px(pen,12,2,2,0xD88D88);
            px(pen,20,1,2,0x4A4034);
            px(21,16,pen-19,2,0xE35D50);

        } else if (typing) {
            // Small laptop
            px(24,10,13,12,0x9A9A9A);
            px(25,11,11,9,0x24343D);

            px(27,13,7,1,0x83BA9B);
            px(27,15,5,1,0x83BA9B);
            px(27,17,8,1,0x83BA9B);

            px(20,21,18,2,0xB1B1B1);

            // Moving hands
            px(20+(f%2),19,4,2,0xE35D50);

        } else {
            // Reaches toward the lamp
            px(22,13,12,2,0xE35D50);
            px(33,10,2,5,0xFFAB91);
        }

    } else if (scrolling) {
        // Phone body
        px(26,7,11,19,0x777777);
        px(27,9,9,14,0x211D28);
        px(30,8,3,1,0xBBBBBB);
        px(30,24,3,1,0xBBBBBB);

        // Animated short-video feed
        CGContextSaveGState(ctx);
        CGContextClipToRect(ctx,
            CGRectMake(27,9,9,14));

        double scroll = fmod(t,2.8);
        CGFloat offset = scroll>2.1
            ? (scroll-2.1)/0.7*15 : 0;

        unsigned int colors[] = {
            0xD07898,0x849BBC,
            0x9BB78B,0xC8A778
        };

        int clip = (int)(t/2.8)%4;

        for(int i=0;i<2;i++) {
            CGFloat sy=9+i*15-offset;

            px(27,sy,9,14,
                colors[(clip+i)%4]);

            px(29,sy+3,4,5,0xF0DBC7);
            px(28,sy+10,6,1,0xEEEEEE);
            px(28,sy+12,4,1,0xDDDDDD);
        }

        CGContextRestoreGState(ctx);

        // Thumb swipes upward
        CGFloat thumbY = scroll>2.1
            ? 21-(scroll-2.1)*12 : 20;

        px(24,thumbY,5,2,0xFFAB91);
        px(22,20,4,2,0xE35D50);

    } else if (coffee) {
        // Coffee cup rises toward the mouth
        CGFloat lift = fabs(sin(t*2))*5;
        CGFloat x = 28-lift;
        CGFloat y = 20-lift;

        px(x,y,9,7,0xE3D4BC);
        px(x+9,y+1,3,4,0xE3D4BC);
        px(x+10,y+2,1,2,0x594A40);
        px(x+1,y,7,2,0x79513A);

        px(x+2,y-3-f%3,1,3,0x777777);
        px(x+6,y-5-f%3,1,3,0x999999);
        px(22,18,x-20,2,0xE35D50);

    } else {
        // Relaxing on the sofa
        px(9,14,4,1,0x382320);
        px(17,14,4,1,0x382320);

        px(29,7,4,1,0x888888);
        px(31,8,1,1,0x888888);
        px(30,9,1,1,0x888888);
        px(29,10,4,1,0x888888);
    }

    CGContextRestoreGState(ctx);
}


- (void)transitionTick:(NSTimer *)timer {
    double elapsed =
        NSProcessInfo.processInfo.systemUptime
        - self.transitionStart;

    self.needsDisplay = YES;

    if (elapsed >= 0.9 || self.fxActive) {
        [self.transitionTimer invalidate];
        self.transitionTimer = nil;
        self.transitionStart = 0;
    }
}

- (void)beginRoutineTransition {
    self.previousRoutineMode = self.routineMode;
    self.previousRoutineElapsed = self.routineElapsed;
    self.previousPose = self.pose;

    self.transitionStart =
        NSProcessInfo.processInfo.systemUptime;

    [self.transitionTimer invalidate];

    self.transitionTimer = [NSTimer
        timerWithTimeInterval:1.0/24.0
        target:self
        selector:@selector(transitionTick:)
        userInfo:nil
        repeats:YES];

    [[NSRunLoop mainRunLoop]
        addTimer:self.transitionTimer
        forMode:NSRunLoopCommonModes];
}

- (void)drawRect:(NSRect)dirtyRect {
    if (self.adventureHidden) return;

    double now =
        NSProcessInfo.processInfo.systemUptime;

    double t = (now-self.transitionStart)/0.9;

    if (self.transitionStart <= 0 ||
        t >= 1 || self.fxActive) {

        [self drawTomatoContent:dirtyRect];
        return;
    }

    t = MAX(0,MIN(1,t));

    // Smoothstep easing
    double ease = t*t*(3-2*t);

    CGContextRef ctx =
        NSGraphicsContext.currentContext.CGContext;

    NSInteger currentMode = self.routineMode;
    NSInteger currentPose = self.pose;
    double currentElapsed = self.routineElapsed;

    // Previous scene gradually disappears.
    CGContextSaveGState(ctx);
    CGContextClipToRect(ctx,self.bounds);
    CGContextSetAlpha(ctx,1-ease);
    CGContextBeginTransparencyLayer(ctx,NULL);

    CGContextTranslateCTM(ctx,0,-ease*3);

    self.routineMode = self.previousRoutineMode;
    self.routineElapsed = self.previousRoutineElapsed;
    self.pose = self.previousPose;

    [self drawTomatoContent:dirtyRect];

    CGContextEndTransparencyLayer(ctx);
    CGContextRestoreGState(ctx);

    // Restore the current scene.
    self.routineMode = currentMode;
    self.routineElapsed = currentElapsed;
    self.pose = currentPose;

    // New scene gently slides into place.
    CGContextSaveGState(ctx);
    CGContextClipToRect(ctx,self.bounds);
    CGContextSetAlpha(ctx,ease);
    CGContextBeginTransparencyLayer(ctx,NULL);

    CGContextTranslateCTM(ctx,0,(1-ease)*4);

    [self drawTomatoContent:dirtyRect];

    CGContextEndTransparencyLayer(ctx);
    CGContextRestoreGState(ctx);
}


- (void)drawGrandCelebration {
    CGContextRef ctx =
        NSGraphicsContext.currentContext.CGContext;

    CGContextSaveGState(ctx);

    CGFloat z = MIN(
        self.bounds.size.width/44.0,
        self.bounds.size.height/30.0);

    CGContextTranslateCTM(ctx,
        (self.bounds.size.width-44*z)/2,
        (self.bounds.size.height-30*z)/2);

    CGContextScaleCTM(ctx,z,z);
    CGContextSetShouldAntialias(ctx,false);

    double t = self.fxT;
    BOOL hug = t >= 0.35 && t < 0.8;

    CGFloat jump = hug ? 0 :
        fabs(sin(t*38))*4;

    // Main tomato jumps with joy.
    PartySprite(10,6-jump,1.0,
                0xE35D50,YES,hug);

    if(t > 0.18) {
        double u=MIN(1,(t-0.18)/0.20);
        double ease=u*u*(3-2*u);

        CGFloat left=-12+12*ease;
        CGFloat right=44-16*ease;

        CGFloat bounce= hug ? 0 :
            fabs(sin(t*33))*2;

        // Friends arrive and hug.
        PartySprite(left,12-bounce,0.63,
                    0xEF9474,YES,hug);

        PartySprite(right,12-bounce,0.63,
                    0xE47786,YES,hug);
    }

    if(hug) {
        for(int i=0;i<3;i++) {
            CGFloat x=8+i*12;
            CGFloat y=7-fmod(t*20+i*3,7);
            FXHeart(x,y);
        }
    } else {
        FXPixel(3,3,2,2,0xFFD778);
        FXPixel(38,5,2,2,0xFFD778);
        FXPixel(32,1,2,2,0xFF98AB);
    }

    CGContextRestoreGState(ctx);
}

- (void)drawTomatoContent:(NSRect)dirtyRect {
    if (!self.adventureHidden &&
        self.fxActive && self.fxMode == 24) {
        [self drawGrandCelebration];
        return;
    }

    if(!self.adventureHidden && self.fxActive && self.fxMode==22){[self drawDJSession:self.fxT*5];return;}
    if(!self.adventureHidden && self.fxActive && self.fxMode==23){[self lifeDraw:12 time:self.fxT*3];return;}
    if(!self.adventureHidden && !self.fxActive && self.routineMode==0 && self.lifeScene>0 && self.transitionStart<=0){
        if(self.lifeScene==13)[self drawDJSession:self.lifeTime];else [self lifeDraw:self.lifeScene time:self.lifeTime];return;
    }

    // Upgrade the manual DJ adventure.
    if (!self.adventureHidden &&
        self.fxActive && self.fxMode == 6) {

        [self drawDJSession:self.fxT*4.0];
        return;
    }

    if (self.adventureHidden) return;

    if (self.routineMode > 0 &&
        !self.fxActive &&
        self.petUntil <
            NSProcessInfo.processInfo.systemUptime) {

        [self drawDailyRoutine];
        return;
    }


    CGContextRef adventureCtx =
        NSGraphicsContext.currentContext.CGContext;

    CGContextSaveGState(adventureCtx);
    CGContextTranslateCTM(adventureCtx,
        self.fxShift,-self.fxLift);
    CGContextClipToRect(adventureCtx, self.bounds);
    CGContextTranslateCTM(adventureCtx,
        self.bridgeOffset, -self.bridgeLift);

    CGFloat cx = NSMidX(self.bounds);
    CGFloat cy = NSMidY(self.bounds);

    CGContextTranslateCTM(adventureCtx,cx,cy);
    CGContextRotateCTM(adventureCtx,
        self.spinAngle * M_PI / 180.0);

    if (self.motionFlip)
        CGContextScaleCTM(adventureCtx,-1,1);

    CGContextTranslateCTM(adventureCtx,-cx,-cy);

    NSInteger f = self.frameIndex;
    BOOL petting =
        NSProcessInfo.processInfo.systemUptime
        < self.petUntil;

    NSInteger p = petting ? 4 : self.pose;

    CGFloat dx = p == 4 ? (f%8<4?-2:2) : 0;
    CGFloat dy = p == 4 ? (f%4<2?-3:0) :
                 p == 3 ? (f%6<3?-2:0) :
                 p == 1 ? (f%8<4?-1:0) :
                 p == 0 ? (f%12<6?0:1) : 0;

    CGContextSetShouldAntialias(
        NSGraphicsContext.currentContext.CGContext, false);

    void (^px)(int,int,int,int,unsigned int) =
    ^(int x,int y,int w,int h,unsigned int c) {
        [RGB(c) setFill];
        NSRectFill(NSMakeRect(6+x+dx,4+y+dy,w,h));
    };

    px(10,2,3,5,0xE35D50);
    px(6,5,12,13,0xE35D50);
    px(3,8,18,9,0xE35D50);
    px(6,17,12,3,0xE35D50);
    px(18,7,3,10,0xC94E43);
    px(5,9,2,2,0xFFAB91);

    px(10,1,3,5,0x78AC65);
    px(6,4,6,2,0x78AC65);
    px(13,4,5,3,0x78AC65);
    px(10,6,3,3,0x78AC65);

    if (p == 2) {
        px(6,12,4,1,0x382320);
        px(14,12,4,1,0x382320);
        px(10,16,3,1,0x382320);
        if (f%12<6) {
            px(22,0,4,1,0x888888);
            px(24,1,1,1,0x888888);
            px(23,2,1,1,0x888888);
            px(22,3,4,1,0x888888);
        }
    } else if (p == 3 || p == 4) {
        px(7,10,3,1,0x382320);
        px(6,11,1,2,0x382320);
        px(10,11,1,2,0x382320);
        px(15,10,3,1,0x382320);
        px(14,11,1,2,0x382320);
        px(18,11,1,2,0x382320);
        px(9,14,6,3,0x382320);
        px(10,14,4,1,0xFFF0DB);
    } else if (f%30<2) {
        px(6,12,4,1,0x382320);
        px(14,12,4,1,0x382320);
        px(10,15,4,1,0x382320);
    } else {
        px(7,10,2,3,0x382320);
        px(15,10,2,3,0x382320);
        px(10,15,4,1,0x382320);
    }

    if (petting) {
        int lift = f % 6;

        px(-3,3-lift,2,2,0xFF7295);
        px(0,3-lift,2,2,0xFF7295);
        px(-3,5-lift,5,1,0xFF7295);
        px(-2,6-lift,3,1,0xFF7295);
        px(-1,7-lift,1,1,0xFF7295);

        px(24,5-lift,2,2,0xFF98AB);
        px(27,5-lift,2,2,0xFF98AB);
        px(24,7-lift,5,1,0xFF98AB);
        px(25,8-lift,3,1,0xFF98AB);
        px(26,9-lift,1,1,0xFF98AB);

    } else if (p == 4) {
        px(0,4,2,2,0xEAC66E);
        px(24,1,2,2,0xEAC66E);
        px(23,17,2,2,0x78AC65);
    }
    CGContextRestoreGState(adventureCtx);

    if (self.fxActive) {
        double t = self.fxT;
        NSInteger k = self.fxMode;

        if (k == 0 || k == 6) {
            // Music notes
            CGFloat y = 3+sin(t*24)*2;
            FXPixel(34,y,1,7,0xE7B7DB);
            FXPixel(34,y,4,1,0xE7B7DB);
            FXPixel(31,y+6,4,3,0xE7B7DB);

            if (k == 6) {
                // DJ headphones
                FXPixel(12,9,15,2,0xD8D8D8);
                FXPixel(9,11,3,9,0x777777);
                FXPixel(27,11,3,9,0x777777);
                FXPixel(10,11,2,3,0xCCCCCC);
            }
        }

        if (k == 2) {
            for (int i=0;i<3;i++) {
                CGFloat y = 23-fmod(t*30+i*7,20);
                FXHeart(31+i*3,y);
            }
        }

        if (k == 5) {
            // Surprised face
            FXPixel(17,18,4,4,0x382320);
        }

        if (k == 7 || k == 11) {
            unsigned int colors[] = {
                0xFF7466,0xFFD778,0x78AC65,
                0xB4A7DD,0xEEEEEE
            };
            for (int i=0;i<9;i++) {
                CGFloat x = 5+fmod(i*11+t*12,35);
                CGFloat y = fmod(i*7+t*25,28);
                FXPixel(x,y,2,2,colors[i%5]);
            }
        }

        if (k == 8) {
            // Tiny coffee cup
            FXPixel(30,17,8,7,0xE6D5C5);
            FXPixel(38,18,3,4,0xE6D5C5);
            FXPixel(39,19,1,2,0x332821);
            FXPixel(31,17,6,2,0x79513A);
            FXPixel(29,25,12,1,0xCCCCCC);
            FXPixel(33,11-fmod(t*12,5),1,3,0x888888);
        }

        if (k == 9) {
            // Open book
            FXPixel(8,21,11,7,0xE7D6AA);
            FXPixel(20,21,11,7,0xE7D6AA);
            FXPixel(19,22,1,6,0x88745A);
            FXPixel(11,23,6,1,0xA19173);
            FXPixel(22,23,6,1,0xA19173);
            FXPixel(11,25,6,1,0xA19173);
            FXPixel(22,25,6,1,0xA19173);
        }

        if (k == 10) {
            // Waving arm
            CGFloat y = 12+sin(t*35)*4;
            FXPixel(28,15,5,2,0xE35D50);
            FXPixel(32,y,2,7,0xE35D50);
            FXPixel(31,y,4,3,0xFFAB91);
        }

        if (k == 19) {
            // Yawn
            FXPixel(17,17,5,5,0x382320);
            FXPixel(18,20,3,1,0xD98585);
        }
    }
}
@end

@interface LineView : NSView
@property double progress;
@end

@implementation LineView
- (void)drawRect:(NSRect)dirtyRect {
    NSRect r = self.bounds;

    [[NSColor colorWithSRGBRed:0.16 green:0.16 blue:0.16 alpha:1.0] setFill];
    [[NSBezierPath bezierPathWithRoundedRect:r xRadius:1.5 yRadius:1.5] fill];

    CGFloat progress = MAX(0, MIN(1, self.progress));
    NSRect fillRect = r;
    fillRect.size.width = r.size.width * progress;

    if (fillRect.size.width > 0.5) {
        NSBezierPath *path =
            [NSBezierPath bezierPathWithRoundedRect:fillRect xRadius:1.5 yRadius:1.5];
        [NSGraphicsContext saveGraphicsState];
        [path addClip];

        NSColor *leftColor = RGB(0xB51F37);
        NSColor *rightColor = RGB(0xFF7466);

        NSGradient *gradient =
            [[NSGradient alloc] initWithStartingColor:leftColor endingColor:rightColor];
        [gradient drawInRect:r angle:0];

        [NSGraphicsContext restoreGraphicsState];
    }
}
@end


@interface AdventureCanvas : NSView
@property (copy) NSString *lifeStats;

@property NSInteger kind;
@property CGFloat heroX;
@property double phase;
@end


@implementation AdventureCanvas

- (NSView *)hitTest:(NSPoint)point {
    NSView *hit = [super hitTest:point];

    if ([hit isKindOfClass:[TomatoView class]])
        return hit;

    return nil;
}

- (void)drawRect:(NSRect)dirtyRect {
    if (self.kind == 24) {
        double t = self.phase;
        CGFloat w = self.bounds.size.width;
        CGFloat right = MAX(0,w-105);

        unsigned int colors[] = {
            0xFF7466,0xFFD778,0xF6A0C3,
            0x83C777,0xA6B5F0,0xFFF1CC
        };

        // Animated fireworks.
        if(right > 125) {
            CGContextRef ctx =
                NSGraphicsContext.currentContext.CGContext;

            CGContextSaveGState(ctx);
            CGContextClipToRect(ctx,
                CGRectMake(120,0,right-120,30));

            for(int i=0;i<7;i++) {
                double u=fmod(t*4+i*0.23,1.0);

                CGFloat cx=130+fmod(
                    i*83.0,MAX(1,right-140));

                CGFloat cy=15+(i%3)*3;

                if(u<0.22) {
                    CGFloat y=3+u/0.22*(cy-3);

                    FXPixel(cx,y,2,3,0xFFD778);
                    FXPixel(cx,y-4,1,3,0xAA794A);
                } else {
                    double v=(u-0.22)/0.78;
                    CGFloat r=2+v*15;

                    if(v<0.90) {
                        for(int j=0;j<12;j++) {
                            double a=j*M_PI/6;

                            FXPixel(
                                cx+cos(a)*r,
                                cy+sin(a)*r-v*3,
                                v<0.5?2:1,
                                v<0.5?2:1,
                                colors[(i+j/4)%6]);
                        }
                    }
                }
            }

            CGContextRestoreGState(ctx);
        }

        // Friends run in from the right.
        if(t>0.08 && t<0.43) {
            for(int i=0;i<3;i++) {
                double u=MAX(0,MIN(1,
                    (t-0.08-i*0.035)/0.22));

                CGFloat x=(right+25)*(1-u)-20;
                CGFloat y=23+
                    fabs(sin(u*35+i))*2;

                if(u<1)
                    PartySprite(x,y,0.72,
                        colors[i],NO,NO);
            }
        }

        // Small celebratory message.
        if(t>0.43 && t<0.90 && right>220) {
            [@"WELL DONE!" drawAtPoint:
                NSMakePoint(right/2-35,10)
                withAttributes:@{
                    NSFontAttributeName:
                        [NSFont monospacedSystemFontOfSize:10
                            weight:NSFontWeightMedium],
                    NSForegroundColorAttributeName:
                        RGB(0xFFD778)
                }];
        }

        return;
    }

    if(self.lifeStats.length){
        CGFloat w=MAX(0,self.bounds.size.width-100);
        [RGB(0x000000) setFill];NSRectFill(NSMakeRect(0,0,w,30));
        [self.lifeStats drawAtPoint:NSMakePoint(5,8) withAttributes:@{NSFontAttributeName:[NSFont monospacedDigitSystemFontOfSize:12 weight:NSFontWeightMedium],NSForegroundColorAttributeName:RGB(0xE6DAD1)}];return;
    }
    if(self.kind>=20 && self.kind<=22){
        double u=self.phase;CGFloat x=self.heroX;
        CGFloat right=MAX(55,self.bounds.size.width-125);
        if(self.kind==20){ // UFO and tractor beam
            CGFloat a=MAX(0,MIN(right,x+2));
            FXPixel(a+2,24,30,3,0x9DA5B0);FXPixel(a+7,27,20,2,0x7CBED3);FXPixel(a,21,34,3,0x666C79);
            for(int i=0;i<4;i++)FXPixel(a+3+i*8,22,2,1,0xE8C478);
            if(u>0.18 && u<0.82){for(int j=0;j<8;j++)FXPixel(a+8-j,20-j*2,18+j*2,1,0x3A6246);}
        }else if(self.kind==21){ // car, moving wheels
            CGFloat a=x-4;FXPixel(a,1,45,8,0xC34C45);FXPixel(a+8,9,25,5,0xC34C45);FXPixel(a+11,10,9,3,0x9FC4D1);FXPixel(a+23,10,7,3,0x9FC4D1);
            FXPixel(a+5,0,7,4,0x555555);FXPixel(a+32,0,7,4,0x555555);FXPixel(a+7,1,2,2,0xBBBBBB);FXPixel(a+34,1,2,2,0xBBBBBB);
        }else{ // festival, fireworks across the free area
            unsigned int colors[]={0xFF7466,0xE8C478,0x78AC65,0xB4A7DD};
            for(int i=0;i<30;i++){CGFloat cx=20+fmod(i*43,MAX(30,right));CGFloat cy=6+fmod(i*13,20);double r=3+fmod(u*36+i*0.9,13);double a=i*2.4;FXPixel(cx+cos(a)*r,cy+sin(a)*r,2,2,colors[i%4]);}
        }
        return;
    }

    double t = self.phase;
    CGFloat x = self.heroX;
    CGFloat right = MAX(100,self.bounds.size.width-112);
    CGFloat contact = MAX(25,x+32);

    if (self.kind == 12) {
        // Football goal and net
        FXPixel(right-22,6,23,2,0xDDDDDD);
        FXPixel(right-22,6,2,18,0xDDDDDD);
        FXPixel(right,6,2,18,0xDDDDDD);
        FXPixel(right-22,23,24,2,0xDDDDDD);

        for (int i=0;i<4;i++)
            FXPixel(right-18+i*5,8,1,15,0x555555);

        for (int i=0;i<3;i++)
            FXPixel(right-20,10+i*5,20,1,0x555555);

        CGFloat bx;
        CGFloat by;

        if (t<0.38) {
            double u=t/0.38;
            bx=right+(contact-right)*u;
            by=7+fabs(sin(u*3*M_PI))*3;
        } else if (t<0.75) {
            double u=(t-0.38)/0.37;
            bx=contact+(right-12-contact)*u;
            by=7+sin(M_PI*u)*13;
        } else {
            bx=right-12;
            by=8;

            [@"GOAL!" drawAtPoint:
                NSMakePoint(right-64,12)
                withAttributes:@{
                    NSFontAttributeName:
                        [NSFont monospacedSystemFontOfSize:10
                        weight:NSFontWeightBold],
                    NSForegroundColorAttributeName:RGB(0x78CC75)
                }];
        }

        FXBall(bx,by,0xEEEEEE);
        FXPixel(bx+2,by+2,2,2,0x333333);

    } else if (self.kind == 13) {
        // TomatoLemonTennis: five shots, the last one is a winner.
        CGContextRef ctx = NSGraphicsContext.currentContext.CGContext;
        CGContextSaveGState(ctx);
        CGFloat edge = MAX(0, self.bounds.size.width-100);
        CGContextClipToRect(ctx, CGRectMake(0,0,edge,30));
        CGContextSetShouldAntialias(ctx,false);

        CGFloat lemonHome = MAX(contact+47,right-17);
        lemonHome = MIN(lemonHome,edge-22);
        CGFloat leftHit = contact+2;
        CGFloat rightHit = lemonHome-9;
        CGFloat net = (leftHit+rightHit)/2;
        // Entrance, match, defeat, exit. Coordinates here are bottom-up.
        double enter = MIN(1,t/0.12);
        double leave = MAX(0,MIN(1,(t-0.88)/0.12));
        double arrive = enter*enter*(3-2*enter);
        double exit = leave*leave*(3-2*leave);
        CGFloat lx = lemonHome+26*(1-arrive)+26*exit;
        BOOL lost = t >= 0.74;
        double u = MAX(0,MIN(0.999999,(t-0.12)/0.62))*5;
        NSInteger leg = (NSInteger)u;
        double f = u-leg;
        BOOL lemonSwing = (leg%2==0 && f>0.78 && leg<4) ||
                          (leg%2==1 && f<0.20);
        BOOL tomatoSwing = (leg%2==0 && f<0.20) ||
                           (leg%2==1 && f>0.78);
        CGFloat ly = 3 + (!lost && lemonSwing ? 2 : 0);

        // Court and short net, below the ball trajectory.
        FXPixel(net-1,5,2,10,0xBFC5C7);
        FXPixel(net-5,14,10,1,0xE0E0E0);
        for(int i=0;i<3;i++) FXPixel(net-4,6+i*3,8,1,0x555B60);
        FXPixel(net-4,5,1,9,0x888888);
        FXPixel(net+4,5,1,9,0x888888);

        // Rackets, drawn with a little swing at each contact.
        void (^racket)(CGFloat,CGFloat,BOOL,BOOL) =
        ^(CGFloat rx,CGFloat ry,BOOL faceRight,BOOL swing) {
            CGFloat dir=faceRight?1:-1;
            CGFloat ox=rx+dir*(swing?4:1);
            FXPixel(rx,ry,2,7,0xB7A27D);
            FXPixel(ox-3,ry+6,8,9,0xCAD2D6);
            FXPixel(ox-2,ry+7,6,7,0x313B40);
            FXPixel(ox,ry+7,1,7,0x828E95);
            FXPixel(ox+2,ry+7,1,7,0x828E95);
            FXPixel(ox-2,ry+9,6,1,0x828E95);
            FXPixel(ox-2,ry+11,6,1,0x828E95);
        };
        if(t<0.82) racket(contact-2,7,YES,tomatoSwing);

        // A yellow, pointed pixel lemon with a green leaf and expressive face.
        FXPixel(lx+5,ly,7,2,0xD6A52D);
        FXPixel(lx+2,ly+2,13,4,0xF4C844);
        FXPixel(lx,ly+6,17,8,0xF8D74C);
        FXPixel(lx+2,ly+14,13,4,0xF8D74C);
        FXPixel(lx+5,ly+18,7,2,0xF8D74C);
        FXPixel(lx+7,ly+20,3,2,0xF8D74C);
        FXPixel(lx+14,ly+6,3,8,0xDEAF31);
        FXPixel(lx+3,ly+13,2,3,0xFFF1A0);
        FXPixel(lx+8,ly+21,2,2,0x78AC65);
        FXPixel(lx+10,ly+22,5,1,0x92C679);
        if(lost) {
            FXPixel(lx+3,ly+11,3,1,0x554128);
            FXPixel(lx+10,ly+11,3,1,0x554128);
            FXPixel(lx+6,ly+5,5,1,0x554128);
            FXPixel(lx+5,ly+4,1,1,0x554128);
            FXPixel(lx+11,ly+4,1,1,0x554128);
            FXPixel(lx+3,ly+8,1,2,0x81C4E6);
        } else {
            FXPixel(lx+4,ly+10,2,3,0x554128);
            FXPixel(lx+10,ly+10,2,3,0x554128);
            FXPixel(lx+7,ly+6,3,1,0x554128);
        }
        racket(lx-7,lost?3:7,NO,lemonSwing && !lost);

        // Five alternating shots, ending with an unreachable high shot.
        if(t>=0.12 && t<0.74) {
            CGFloat a=(leg%2==0)?leftHit:rightHit;
            CGFloat b=(leg%2==0)?rightHit:leftHit;
            if(leg==4) b=MIN(edge-5,lemonHome+19);
            CGFloat bx=a+(b-a)*f;
            CGFloat by=13+sin(M_PI*f)*(leg==4?10:8);
            if(leg==4) by=13+12*sin(M_PI*f*0.72);
            FXPixel(bx-2,by-1,2,2,0x637B36);
            FXPixel(bx,by,3,4,0xD4E66B);
            FXPixel(bx-1,by+1,5,2,0xD4E66B);
            FXPixel(bx,by+2,1,1,0xF2F9BA);
        }
        if(lost) {
            CGFloat mx = MAX(45,MIN(net-20,edge-45));
            [@"WIN!" drawAtPoint:NSMakePoint(mx,18)
                withAttributes:@{NSFontAttributeName:
                    [NSFont monospacedSystemFontOfSize:10 weight:NSFontWeightBold],
                    NSForegroundColorAttributeName:RGB(0xFFD778)}];
            for(int i=0;i<5;i++) {
                double angle=i*1.3;
                CGFloat radius=5+fmod((t-0.74)*36+i,9);
                FXPixel(contact-12+cos(angle)*radius,20+sin(angle)*radius,
                        2,2,i%2?0xFF7466:0xFFD778);
            }
        }
        CGContextRestoreGState(ctx);
    } else if (self.kind == 14) {
        // Basketball hoop
        FXPixel(right,9,2,20,0x999999);
        FXPixel(right-9,23,11,2,0xDDDDDD);
        FXPixel(right-20,19,16,2,0xF17A43);

        for(int i=0;i<4;i++) {
            FXPixel(right-19+i*4,13,1,6,0x888888);
        }
        FXPixel(right-16,12,9,1,0x888888);

        CGFloat bx;
        CGFloat by;

        if (t<0.25) {
            bx=contact;
            by=6+fabs(sin(t*40))*10;
        } else if (t<0.75) {
            double u=(t-0.25)/0.50;
            bx=contact+(right-14-contact)*u;
            by=13+sin(M_PI*u)*13+u*5;
        } else {
            bx=right-14;
            by=MAX(2,18-(t-0.75)*65);
        }

        FXBall(bx,by,0xE38B40);
        FXPixel(bx+2,by,1,6,0x744025);
        FXPixel(bx,by+3,6,1,0x744025);

        if(t>0.8) {
            [@" +2" drawAtPoint:NSMakePoint(right-45,17)
                withAttributes:@{
                    NSFontAttributeName:
                        [NSFont monospacedSystemFontOfSize:11
                        weight:NSFontWeightBold],
                    NSForegroundColorAttributeName:RGB(0xFFD778)
                }];
        }
    }
}
@end


@interface Pomodoro : NSObject
<NSApplicationDelegate,NSTouchBarDelegate>

@property (strong) NSTouchBar *bar;
@property (strong) NSStatusItem *status;
@property (strong) TomatoView *tomato;
@property (strong) LineView *line;
@property (strong) NSTextField *clock;
@property (strong) NSButton *play;
@property (strong) NSTimer *timer;
@property (strong) NSTimer *animation;
@property (strong) NSDate *deadline;

@property NSInteger remaining;
@property NSInteger duration;
@property BOOL running;
@property BOOL resting;
@property BOOL paused;
@property BOOL visible;
// TomatoBarDualDisplay
@property BOOL tbTouchAvailable;
@property BOOL tbScreenMode;
@property (strong) NSPanel *tbPanel;
@property (strong) NSCustomTouchBarItem *tbScreenTomatoItem;
@property (strong) NSCustomTouchBarItem *tbScreenMainItem;
- (void)tbCreateScreenPanel;
- (void)tbSelectDisplay:(NSMenuItem *)sender;
- (void)tbCreateTouchBar;

@property double celebrateUntil;
@property NSInteger lifeForced;
@property double lifeLastAction,lifeRapidStart,lifeMark;
@property NSInteger lifeRapidCount;
@property double lifeSeconds;
@property NSInteger lifeCompleted;
@property (copy) NSString *lifeDay;
@property BOOL lifeCelebrated,lifeDragging,lifeStatsActive;
@property CGFloat lifeDragX;
// TomatoDragFix2026
@property CGFloat lifeDragBaseX;
@property NSUInteger lifeOverlayToken;
@property (strong) NSTimer *lifeReturnTimer;

@property (strong) AdventureCanvas *adventureCanvas;
@property (strong) TomatoView *adventureHero;
@property (strong) NSTimer *adventureTimer;
@property (strong) NSLayoutConstraint *clockConstraint;
@property (strong) NSMutableArray<NSNumber *> *adventureDeck;
@property NSInteger lastAdventure;
@property NSInteger adventureKind;
@property NSInteger queuedAdventures;
// InstantAdventureSwitch
@property (strong) NSTimer *switchTimer;
@property NSInteger switchPhase;
@property double switchStarted;
@property CGFloat switchFromAlpha;
@property double adventureStart;
@property double adventureDuration;
@property CGFloat adventureLastX;
@property CGFloat adventureHomeX;
@property CGFloat clockBase;
@property NSPoint clockOriginalOrigin;
@end

@implementation Pomodoro

// TomatoBarReleaseV1
- (void)tbCreateTouchBar {
    if (!self.tbTouchAvailable || self.bar) return;
    self.bar = [NSTouchBar new];
    self.bar.delegate = self;
    self.bar.defaultItemIdentifiers = @[@"main"];
    self.bar.escapeKeyReplacementItemIdentifier = @"esc";
}

- (void)tbCreateScreenPanel {
    if (self.tbPanel) return;
    NSScreen *screen = self.status.button.window.screen ?: NSScreen.mainScreen ?: NSScreen.screens.firstObject;
    NSRect available = screen.visibleFrame;
    CGFloat width = MIN(684.0, MAX(290.0, available.size.width - 24));
    CGFloat height = 46.0;
    NSRect frame = NSMakeRect(NSMaxX(available)-width-12, NSMaxY(available)-height-10, width, height);
    NSPanel *panel = [[NSPanel alloc] initWithContentRect:frame
        styleMask:NSWindowStyleMaskBorderless | NSWindowStyleMaskNonactivatingPanel
        backing:NSBackingStoreBuffered defer:NO];
    panel.releasedWhenClosed = NO;
    panel.floatingPanel = YES;
    panel.hidesOnDeactivate = NO;
    panel.level = NSFloatingWindowLevel;
    panel.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces | NSWindowCollectionBehaviorFullScreenAuxiliary;
    panel.movableByWindowBackground = YES;
    panel.opaque = NO;
    panel.backgroundColor = NSColor.clearColor;
    panel.hasShadow = YES;
    panel.appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    panel.title = @"TomatoBar";

    NSView *root = [[NSView alloc] initWithFrame:NSMakeRect(0,0,width,height)];
    root.wantsLayer = YES;
    root.layer.backgroundColor = RGB(0x111111).CGColor;
    root.layer.cornerRadius = 12;
    root.layer.borderColor = RGB(0x343434).CGColor;
    root.layer.borderWidth = 0.7;
    root.layer.masksToBounds = YES;
    panel.contentView = root;

    // Reuse exactly the same native views and animation engine as the Touch Bar.
    // No second timer, no second animation state.
    self.tbScreenTomatoItem = (NSCustomTouchBarItem *)[self touchBar:nil makeItemForIdentifier:@"esc"];
    self.tbScreenMainItem = (NSCustomTouchBarItem *)[self touchBar:nil makeItemForIdentifier:@"main"];
    NSView *pet = self.tbScreenTomatoItem.view;
    NSView *main = self.tbScreenMainItem.view;
    pet.frame = NSMakeRect(8,8,44,30);
    main.frame = NSMakeRect(58,8,width-66,30);
    pet.autoresizingMask = NSViewMaxXMargin;
    main.autoresizingMask = NSViewWidthSizable;
    [root addSubview:pet];
    [root addSubview:main];
    [root layoutSubtreeIfNeeded];
    self.tbPanel = panel;
    [self refresh];
}

- (void)tbSelectDisplay:(NSMenuItem *)sender {
    BOOL screenMode = sender.tag == 1;
    if (!screenMode && !self.tbTouchAvailable) return;
    if (self.tbScreenMode == screenMode) {
        self.visible = YES;
        [self present];
        return;
    }
    [self hide]; // stops visual effects only; the focus/break timer keeps running
    [self.tomato.transitionTimer invalidate];
    self.tomato.transitionTimer = nil;
    self.adventureHero.lifeGestureToken++;
    self.adventureHero.lifeTapToken++;
    self.bar.delegate = nil;
    self.bar = nil;
    self.tbPanel = nil;
    self.tbScreenTomatoItem = nil;
    self.tbScreenMainItem = nil;
    self.tomato = nil;
    self.clock = nil;
    self.line = nil;
    self.play = nil;
    self.adventureCanvas = nil;
    self.adventureHero = nil;
    self.tbScreenMode = screenMode;
    [NSUserDefaults.standardUserDefaults setBool:screenMode forKey:@"TBScreenMode"];
    self.visible = YES;
    [self present];
    [self refresh];
}

- (NSInteger)focusSeconds {
    NSInteger m = [NSUserDefaults.standardUserDefaults integerForKey:@"TBFocusMinutes"];
    return (m>=1 && m<=120 ? m : 25)*60;
}
- (NSInteger)breakSeconds {
    NSInteger m = [NSUserDefaults.standardUserDefaults integerForKey:@"TBBreakMinutes"];
    return (m>=1 && m<=60 ? m : 5)*60;
}
- (void)tbSetFocus:(NSMenuItem *)sender {
    [NSUserDefaults.standardUserDefaults setInteger:sender.tag forKey:@"TBFocusMinutes"];
    if (!self.running && !self.paused && !self.resting) [self reset:nil];
}
- (void)tbSetBreak:(NSMenuItem *)sender {
    [NSUserDefaults.standardUserDefaults setInteger:sender.tag forKey:@"TBBreakMinutes"];
}
- (void)tbToggleVisibility:(id)sender {
    self.visible = !self.visible;
    if (self.visible) [self present]; else [self hide];
}
- (void)tbLogin:(id)sender {
    if (@available(macOS 13.0, *)) {
        SMAppService *service = [SMAppService mainAppService];
        if (service.status == SMAppServiceStatusRequiresApproval) {
            [SMAppService openSystemSettingsLoginItems];
            return;
        }
        NSError *error = nil;
        BOOL ok = service.status == SMAppServiceStatusEnabled
            ? [service unregisterAndReturnError:&error]
            : [service registerAndReturnError:&error];
        if (!ok) {
            NSAlert *alert = [NSAlert new];
            alert.messageText = @"Launch at login";
            alert.informativeText = error.localizedDescription ?: @"Open System Settings > General > Login Items.";
            [NSApp activateIgnoringOtherApps:YES];
            [alert runModal];
        }
    }
}
- (void)tbAbout:(id)sender {
    NSAlert *alert = [NSAlert new];
    alert.messageText = @"TomatoBar 1.5";
    alert.informativeText = @"Your tiny productivity companion.\n\nAn interactive Pomodoro for Mac, with Screen and Touch Bar modes.\nWorks offline.\n\nmade by onur";
    alert.icon = NSApp.applicationIconImage;
    [alert addButtonWithTitle:@"OK"];
    [NSApp activateIgnoringOtherApps:YES];
    [alert runModal];
}
- (NSMenuItem *)tbItem:(NSString *)title action:(SEL)action {
    NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:title action:action keyEquivalent:@""];
    item.target = self;
    return item;
}
- (NSMenuItem *)tbDurationMenu:(BOOL)focus {
    NSInteger current = (focus ? [self focusSeconds] : [self breakSeconds])/60;
    NSString *title = [NSString stringWithFormat:@"%@: %ld min", focus ? @"Focus" : @"Break", (long)current];
    NSMenuItem *root = [[NSMenuItem alloc] initWithTitle:title action:NULL keyEquivalent:@""];
    NSMenu *sub = [[NSMenu alloc] initWithTitle:title];
    NSArray *values = focus ? @[@15,@25,@30,@45,@50,@60,@90] : @[@3,@5,@10,@15,@20];
    for (NSNumber *n in values) {
        NSMenuItem *item = [self tbItem:[NSString stringWithFormat:@"%@ min",n] action:focus ? @selector(tbSetFocus:) : @selector(tbSetBreak:)];
        item.tag = n.integerValue;
        item.state = item.tag == current ? NSControlStateValueOn : NSControlStateValueOff;
        [sub addItem:item];
    }
    root.submenu = sub;
    return root;
}
- (NSMenu *)tbMenu {
    NSMenu *menu = [NSMenu new];
    menu.autoenablesItems = NO;
    NSMenuItem *heading = [[NSMenuItem alloc] initWithTitle:@"TomatoBar" action:NULL keyEquivalent:@""];
    heading.enabled = NO;
    [menu addItem:heading];
    NSMenuItem *touchMode = [self tbItem:@"Touch Bar" action:@selector(tbSelectDisplay:)];
    touchMode.tag = 0;
    touchMode.state = !self.tbScreenMode ? NSControlStateValueOn : NSControlStateValueOff;
    touchMode.enabled = self.tbTouchAvailable;
    [menu addItem:touchMode];
    NSMenuItem *screenMode = [self tbItem:@"Screen Mode" action:@selector(tbSelectDisplay:)];
    screenMode.tag = 1;
    screenMode.state = self.tbScreenMode ? NSControlStateValueOn : NSControlStateValueOff;
    [menu addItem:screenMode];
    NSString *displayName = self.tbScreenMode ? @"Screen Panel" : @"Touch Bar";
    [menu addItem:[self tbItem:[NSString stringWithFormat:@"%@ %@", self.visible ? @"Hide" : @"Show", displayName] action:@selector(tbToggleVisibility:)]];
    [menu addItem:NSMenuItem.separatorItem];
    [menu addItem:[self tbItem:self.running ? @"Pause timer" : @"Start timer" action:@selector(toggle:)]];
    [menu addItem:[self tbItem:@"Reset timer" action:@selector(reset:)]];
    [menu addItem:[self tbItem:@"Start break" action:@selector(takeBreak:)]];
    [menu addItem:NSMenuItem.separatorItem];
    [menu addItem:[self tbDurationMenu:YES]];
    [menu addItem:[self tbDurationMenu:NO]];
    if (@available(macOS 13.0, *)) {
        SMAppServiceStatus state = [SMAppService mainAppService].status;
        NSMenuItem *login = [self tbItem:state == SMAppServiceStatusRequiresApproval ? @"Approve launch at login…" : @"Launch at login" action:@selector(tbLogin:)];
        login.state = state == SMAppServiceStatusEnabled ? NSControlStateValueOn : NSControlStateValueOff;
        [menu addItem:login];
    }
    [menu addItem:NSMenuItem.separatorItem];
    [menu addItem:[self tbItem:@"About TomatoBar" action:@selector(tbAbout:)]];
    NSMenuItem *quit = [[NSMenuItem alloc] initWithTitle:@"Quit TomatoBar" action:@selector(terminate:) keyEquivalent:@"q"];
    quit.target = NSApp;
    [menu addItem:quit];
    return menu;
}


- (void)setAdventureOpacity:(CGFloat)alpha {
    self.tomato.alphaValue = alpha;
    self.adventureCanvas.alphaValue = alpha;
}

- (void)resetAdventureSwitch {
    [self.switchTimer invalidate];
    self.switchTimer = nil;
    self.switchPhase = 0;
    [self setAdventureOpacity:1.0];
}

- (void)switchAdventureTick:(NSTimer *)timer {
    double now =
        NSProcessInfo.processInfo.systemUptime;

    double duration =
        self.switchPhase == 1 ? 0.14 : 0.20;

    double t = MAX(0,MIN(1,
        (now-self.switchStarted)/duration));

    double ease = t*t*(3-2*t);

    if (self.switchPhase == 1) {
        [self setAdventureOpacity:
            self.switchFromAlpha*(1-ease)];

        if (t >= 1) {
            [self restoreAdventure];

            self.queuedAdventures = 0;
            self.switchPhase = 2;
            self.switchStarted = now;

            [self setAdventureOpacity:0];
            [self queueAdventure];
        }

    } else if (self.switchPhase == 2) {
        [self setAdventureOpacity:ease];

        if (t >= 1)
            [self resetAdventureSwitch];
    }
}

- (void)switchAdventureNow {
    self.queuedAdventures = 0;

    if (self.switchPhase == 1)
        return;

    [self.switchTimer invalidate];

    self.switchFromAlpha =
        self.tomato.alphaValue;

    self.switchPhase = 1;
    self.switchStarted =
        NSProcessInfo.processInfo.systemUptime;

    self.switchTimer = [NSTimer
        timerWithTimeInterval:1.0/40.0
        target:self
        selector:@selector(switchAdventureTick:)
        userInfo:nil
        repeats:YES];

    self.switchTimer.tolerance = 0.003;

    [[NSRunLoop mainRunLoop]
        addTimer:self.switchTimer
        forMode:NSRunLoopCommonModes];
}



- (NSString *)lifeDate {
    NSDateFormatter *f=[NSDateFormatter new];f.locale=[[NSLocale alloc]initWithLocaleIdentifier:@"en_US_POSIX"];f.dateFormat=@"yyyy-MM-dd";return [f stringFromDate:[NSDate date]];
}
- (void)lifeLoadDay {
    NSString *day=[self lifeDate];if([self.lifeDay isEqualToString:day])return;
    self.lifeDay=day; NSUserDefaults *d=NSUserDefaults.standardUserDefaults;
    NSDictionary *record=[d dictionaryForKey:[@"LifePlus." stringByAppendingString:day]];
    self.lifeSeconds=[record[@"seconds"] doubleValue];self.lifeCompleted=[record[@"completed"] integerValue];self.lifeCelebrated=[record[@"celebrated"] boolValue];
}
- (void)lifeSave {
    if(!self.lifeDay)return;
    [NSUserDefaults.standardUserDefaults setObject:@{@"seconds":@(self.lifeSeconds),@"completed":@(self.lifeCompleted),@"celebrated":@(self.lifeCelebrated)} forKey:[@"LifePlus." stringByAppendingString:self.lifeDay]];
}
- (void)lifeAccount {
    double now=NSDate.date.timeIntervalSince1970;
    [self lifeLoadDay];
    if(self.lifeMark>0 && self.running && !self.resting){self.lifeSeconds+=MAX(0,MIN((double)self.remaining,now-self.lifeMark));[self lifeSave];}
    self.lifeMark=now;
}
- (void)lifeForce:(NSInteger)kind {
    [self lifeClearOverlay];
    if(self.adventureTimer)[self cancelAdventure];
    self.lifeForced=kind+1;[self startAdventure];
}
- (void)lifeIdle {
    if(self.adventureTimer || self.lifeDragging || self.lifeStatsActive)return;
    self.tomato.lifeScene=0;
    double now=NSProcessInfo.processInfo.systemUptime;
    if(self.running || self.paused || now<self.celebrateUntil)return;
    double quiet=now-self.lifeLastAction;
    if(quiet<12)return;
    double phase=fmod(quiet-12,50);
    if(phase>12)return;
    NSInteger hour=[[NSCalendar currentCalendar] component:NSCalendarUnitHour fromDate:NSDate.date];
    NSInteger slot=(NSInteger)((quiet-12)/50);
    NSInteger scene=11;
    if(slot%3!=2){if(hour>=6 && hour<11)scene=9;else if(hour>=11 && hour<15)scene=10;else if(hour>=17 && hour<23)scene=13;else if(hour>=23 || hour<6)scene=8;else scene=7;}
    self.tomato.lifeScene=scene;self.tomato.lifeTime=phase;
}
- (void)lifeClearOverlay {
    self.lifeOverlayToken++;
    [self.lifeReturnTimer invalidate];self.lifeReturnTimer=nil;
    if(self.lifeDragging || self.lifeStatsActive){
        self.lifeDragging=NO;self.lifeStatsActive=NO;self.adventureCanvas.lifeStats=nil;
        self.adventureHero.hidden=NO;[self restoreAdventure];
    }
}
- (void)lifeStats {
    [self lifeClearOverlay];if(self.adventureTimer)[self cancelAdventure];
    [self lifeAccount];self.lifeStatsActive=YES;self.clockOriginalOrigin=self.clock.frame.origin;self.adventureCanvas.kind=-1;self.adventureHero.hidden=YES;
    NSInteger m=(NSInteger)(self.lifeSeconds/60);
    self.adventureCanvas.lifeStats=[NSString stringWithFormat:@"TODAY  %02ldh %02ldm    |    %ld POMODORO",(long)(m/60),(long)(m%60),(long)self.lifeCompleted];
    self.adventureCanvas.hidden=NO;self.adventureCanvas.needsDisplay=YES;
    NSUInteger token=++self.lifeOverlayToken;__weak Pomodoro *weak=self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,4*NSEC_PER_SEC),dispatch_get_main_queue(),^{Pomodoro *v=weak;if(v && v.lifeOverlayToken==token)[v lifeClearOverlay];});
}
- (void)lifeDragAt:(CGFloat)dx {
    if(!self.lifeDragging){
        CGFloat initialX = NAN;

        if(self.adventureTimer &&
           !self.adventureCanvas.hidden &&
           !self.adventureHero.hidden) {
            initialX = NSMinX(self.adventureHero.frame);
        }
        [self lifeClearOverlay];if(self.adventureTimer)[self cancelAdventure];
        self.lifeDragging=YES;self.clockOriginalOrigin=self.clock.frame.origin;self.tomato.routineMode=0;self.tomato.lifeScene=0;
        [self.tomato.transitionTimer invalidate];self.tomato.transitionTimer=nil;self.tomato.transitionStart=0;
        self.adventureCanvas.kind=-1;self.adventureCanvas.hidden=NO;self.adventureHero.hidden=NO;
        self.adventureHomeX=-(self.tomato.bounds.size.width+6);
        if(self.tomato.window && self.tomato.window==self.adventureCanvas.window){CGFloat a=[self.tomato convertPoint:NSZeroPoint toView:nil].x-[self.adventureCanvas convertPoint:NSZeroPoint toView:nil].x;if(a< -20 && a> -100)self.adventureHomeX=a;}
        self.lifeDragBaseX = isfinite(initialX)
            ? initialX : self.adventureHomeX;
    }

    self.adventureCanvas.kind = -1;
    self.adventureCanvas.phase = 0;
    self.adventureCanvas.lifeStats = nil;
    self.adventureCanvas.needsDisplay = YES;

    CGFloat home=self.adventureHomeX;CGFloat far=MAX(0,NSMaxX(self.line.frame)-44);
    self.lifeDragX=MAX(home,MIN(far,self.lifeDragBaseX+dx));
    self.tomato.adventureHidden=NO;self.tomato.bridgeOffset=self.lifeDragX-home;self.tomato.bridgeLift=0;self.tomato.pose=3;
    self.adventureHero.pose=3;self.adventureHero.fxActive=NO;self.adventureHero.spinAngle=0;self.adventureHero.motionFlip=NO;
    [self.adventureHero setFrameOrigin:NSMakePoint(self.lifeDragX,0)];self.tomato.needsDisplay=YES;self.adventureHero.needsDisplay=YES;
}
- (void)lifeReleaseDrag {
    if(!self.lifeDragging)return;
    [self.lifeReturnTimer invalidate];double start=NSProcessInfo.processInfo.systemUptime;CGFloat from=self.lifeDragX,home=self.adventureHomeX;
    __weak Pomodoro *weak=self;
    self.lifeReturnTimer=[NSTimer timerWithTimeInterval:1.0/24 repeats:YES block:^(NSTimer *timer){
        Pomodoro *v=weak;if(!v){[timer invalidate];return;}
        double t=MIN(1,(NSProcessInfo.processInfo.systemUptime-start)/0.45);double e=t*t*(3-2*t);[v lifeDragAt:home+(from-home)*(1-e)-v.lifeDragBaseX];if(t>=1)[v lifeClearOverlay];
    }];[[NSRunLoop mainRunLoop] addTimer:self.lifeReturnTimer forMode:NSRunLoopCommonModes];
}
- (void)lifeGesture:(NSInteger)kind delta:(CGFloat)dx {
    if(!self.visible)return;double now=NSProcessInfo.processInfo.systemUptime;self.lifeLastAction=now;self.tomato.lifeScene=0;
    if(kind==3){[self lifeDragAt:dx];return;}if(kind==4){[self lifeReleaseDrag];return;}if(kind==2){return;}
    [self lifeClearOverlay];
    if(now-self.lifeRapidStart>2.2){self.lifeRapidStart=now;self.lifeRapidCount=0;}
    self.lifeRapidCount+=kind==1?2:1;
    if(self.lifeRapidCount>=5){self.lifeRapidCount=0;[self lifeForce:23];return;}
    if(kind==1){[self lifeForce:11];return;}
    [self queueAdventure];
}


- (void)triggerDJ:(NSNotification *)note {
    if (self.adventureTimer)
        [self cancelAdventure];

    if (!self.visible) {
        self.visible = YES;
        [self present];
    }

    if (!self.adventureDeck)
        self.adventureDeck = [NSMutableArray array];

    [self.adventureDeck removeObject:@6];
    [self.adventureDeck addObject:@6];

    [self startAdventure];
}



- (NSInteger)nextAdventure {
    if(self.lifeForced){NSInteger k=self.lifeForced-1;self.lifeForced=0;return k;}
    uint32_t rare=arc4random_uniform(100);
    if(rare<3)return 20+rare;

    if (self.adventureDeck.count == 0) {
        self.adventureDeck = [NSMutableArray array];

        for (NSInteger i=0;i<20;i++)
            [self.adventureDeck addObject:@(i)];

        for (NSInteger i=19;i>0;i--)
            [self.adventureDeck exchangeObjectAtIndex:i
                withObjectAtIndex:arc4random_uniform((uint32_t)i+1)];

        if (self.adventureDeck.lastObject.integerValue
                == self.lastAdventure)
            [self.adventureDeck exchangeObjectAtIndex:0
                withObjectAtIndex:19];
    }

    NSInteger result =
        self.adventureDeck.lastObject.integerValue;

    [self.adventureDeck removeLastObject];
    self.lastAdventure=result;
    return result;
}

- (void)restoreAdventure {
    self.adventureCanvas.lifeStats=nil;
    self.adventureHero.hidden=NO;

    self.tomato.fxActive=NO;
    self.tomato.fxShift=0;
    self.tomato.fxLift=0;
    self.tomato.spinAngle=0;
    self.tomato.motionFlip=NO;
    [self.adventureTimer invalidate];
    self.adventureTimer = nil;

    if (self.clockConstraint) {
        self.clockConstraint.constant = self.clockBase;
    } else if (self.adventureCanvas &&
               self.adventureHero &&
               !self.adventureCanvas.hidden) {
        [self.clock setFrameOrigin:self.clockOriginalOrigin];
    }

    self.clockConstraint = nil;
    self.adventureCanvas.hidden = YES;

    self.tomato.bridgeOffset = 0;
    self.tomato.bridgeLift = 0;
    self.tomato.spinAngle = 0;
    self.tomato.motionFlip = NO;
    self.tomato.adventureHidden = NO;
    self.tomato.petUntil = 0;
    self.tomato.needsDisplay = YES;

    [self.adventureCanvas.superview layoutSubtreeIfNeeded];
}

- (void)cancelAdventure {
    [self resetAdventureSwitch];
    self.queuedAdventures = 0;
    [self restoreAdventure];
}


- (void)startAdventure {
    [self lifeClearOverlay];
    self.tomato.lifeScene=0;

    [self.tomato.transitionTimer invalidate];
    self.tomato.transitionTimer = nil;
    self.tomato.transitionStart = 0;
    self.tomato.routineMode = 0;

    if (!self.visible || !self.adventureCanvas) {
        self.tomato.petUntil =
            NSProcessInfo.processInfo.systemUptime+3;
        return;
    }

    self.adventureKind=[self nextAdventure];

    double durations[]={3,2.5,3,3.5,3,2.5,4,3.5,3,3.5,2.5,3,5.5,8.0,5,4,3.5,4,4.5,3,5,5,5,3,9.0};

    self.adventureDuration =
        durations[self.adventureKind];

    self.adventureStart =
        NSProcessInfo.processInfo.systemUptime;

    BOOL local =
        self.adventureKind<12 ||
        self.adventureKind==19 || self.adventureKind==23;

    self.adventureHomeX =
        -(self.tomato.bounds.size.width+6);

    if (self.tomato.window &&
        self.tomato.window==self.adventureCanvas.window) {
        NSPoint a=[self.tomato
            convertPoint:NSZeroPoint toView:nil];
        NSPoint b=[self.adventureCanvas
            convertPoint:NSZeroPoint toView:nil];
        CGFloat delta=a.x-b.x;
        if(delta>-100 && delta<-20)
            self.adventureHomeX=delta;
    }

    self.adventureLastX=self.adventureHomeX;

    NSView *parent=self.adventureCanvas.superview;
    [parent layoutSubtreeIfNeeded];

    self.clockOriginalOrigin=self.clock.frame.origin;
    self.clockConstraint=nil;

    for(NSLayoutConstraint *c in parent.constraints) {
        if(c.firstItem==self.clock &&
           c.firstAttribute==NSLayoutAttributeLeading &&
           c.active) {
            self.clockConstraint=c;
            self.clockBase=c.constant;
            break;
        }
    }

    self.tomato.fxActive=local;
    self.tomato.fxMode=self.adventureKind;
    self.tomato.adventureHidden=!local;

    self.adventureCanvas.hidden=local;
    self.adventureCanvas.kind=self.adventureKind;
    self.adventureHero.hidden=NO;
    self.adventureHero.fxActive=NO;
    self.adventureHero.spinAngle=0;
    self.adventureHero.motionFlip=NO;

    self.adventureTimer=[NSTimer
        timerWithTimeInterval:1.0/20.0
        target:self selector:@selector(adventureTick:)
        userInfo:nil repeats:YES];

    self.adventureTimer.tolerance=0.008;

    [[NSRunLoop mainRunLoop] addTimer:self.adventureTimer
        forMode:NSRunLoopCommonModes];

    [self adventureTick:nil];
}

- (void)queueAdventure {
    if (self.adventureTimer ||
        self.switchPhase == 1) {
        [self switchAdventureNow];
        return;
    }

    if (self.adventureTimer) {
        self.queuedAdventures =
            MIN(12,self.queuedAdventures+1);
        return;
    }

    [self startAdventure];
}


- (void)adventureTick:(NSTimer *)timer {
    if (self.switchPhase == 1)
        return;

    double now=NSProcessInfo.processInfo.systemUptime;
    double t=(now-self.adventureStart)/
        self.adventureDuration;

    if(t>=1) {
        [self restoreAdventure];

        if(self.queuedAdventures>0 && self.visible) {
            self.queuedAdventures--;
            [self startAdventure];
        }
        return;
    }

    NSInteger k=self.adventureKind;
    if(k==24) {
        self.tomato.adventureHidden=NO;
        self.tomato.routineMode=0;
        self.tomato.lifeScene=0;

        self.tomato.fxActive=YES;
        self.tomato.fxMode=24;
        self.tomato.fxT=t;

        self.tomato.bridgeOffset=0;
        self.tomato.bridgeLift=0;
        self.tomato.fxShift=0;
        self.tomato.fxLift=0;
        self.tomato.spinAngle=0;

        self.adventureHero.hidden=YES;
        self.adventureCanvas.hidden=NO;
        self.adventureCanvas.kind=24;
        self.adventureCanvas.phase=t;

        self.tomato.needsDisplay=YES;
        self.adventureCanvas.needsDisplay=YES;

        return;
    }

    CGFloat q=sin(M_PI*t);
    NSInteger frame=(NSInteger)(now*12);

    if(k<12 || k==19 || k==23) {
        // Local animations: stay in the tomato's home.
        self.tomato.adventureHidden=NO;
        self.tomato.fxActive=YES;
        self.tomato.fxT=t;
        self.tomato.fxMode=k;
        self.tomato.fxShift=0;
        self.tomato.fxLift=0;
        self.tomato.spinAngle=0;
        self.tomato.pose=3;

        switch(k) {
            case 0:
                self.tomato.fxShift=sin(t*22)*3;
                self.tomato.fxLift=fabs(sin(t*24))*3;
                break;
            case 1:
                self.tomato.pose=0;
                if(t>0.2 && t<0.5) frame=0;
                break;
            case 2:
                self.tomato.fxLift=q*2;
                break;
            case 3:
                self.tomato.pose=t<0.7?2:3;
                break;
            case 4:
                self.tomato.spinAngle=sin(t*27)*12;
                break;
            case 5:
                self.tomato.pose=0;
                self.tomato.fxLift=fabs(sin(t*10))*4;
                break;
            case 6:
                self.tomato.fxShift=sin(t*30)*2;
                self.tomato.fxLift=fabs(sin(t*30))*2;
                break;
            case 7:
                self.tomato.pose=4;
                break;
            case 8:
            case 9:
                self.tomato.pose=0;
                break;
            case 10:
                self.tomato.fxShift=-2;
                break;
            case 11:
                self.tomato.fxLift=q*3;
                break;
            case 19:
                self.tomato.pose=t<0.7?2:3;
                break;
        }

        self.tomato.frameIndex=frame;
        self.tomato.needsDisplay=YES;
        return;
    }

    CGFloat home=self.adventureHomeX;
    CGFloat far=MAX(10,MIN(
        NSMaxX(self.line.frame)-44,
        self.adventureCanvas.bounds.size.width-44));

    CGFloat x=home;
    CGFloat y=0;
    NSInteger pose=1;

    if(k>=12 && k<=14) {
        // Sports: stay near the left side.
        CGFloat enter=MIN(1,t/0.12);
        CGFloat leave=MIN(1,(1-t)/0.12);

        x=home+(12-home)*MIN(enter,leave);

        if(k==12 && fabs(t-0.38)<0.09)
            y=4;

        if(k==13) {
            y=t>0.74 && t<0.88 ? fabs(sin((t-0.74)*75))*5
                : fabs(sin(t*8*M_PI))*2;
        }

        if(k==14 && fabs(t-0.25)<0.1)
            y=5;

        pose=k==13 ? (t>0.74?4:1) : (t>0.76?3:1);

    } else if(k==15) {
        // Push the timer a little.
        CGFloat shift=45*q;

        if(self.clockConstraint)
            self.clockConstraint.constant =
                self.clockBase+shift;
        else
            [self.clock setFrameOrigin:NSMakePoint(
                self.clockOriginalOrigin.x+shift,
                self.clockOriginalOrigin.y)];

        [self.adventureCanvas.superview
            layoutSubtreeIfNeeded];

        x=home+(42-home)*q;

    } else if(k==16) {
        // Short walk, not a full-bar run.
        x=home+(MIN(90,far)-home)*q;
        y=fabs(sin(t*12*M_PI))*2;

    } else if(k==17) {
        // Rare full-length sprint.
        x=home+(far-home)*q;
        y=fabs(sin(t*30*M_PI))*3;

    } else if(k==18) {
        // Rare full-length hurdle run.
        x=home+(far-home)*q;
        y=fabs(sin(t*10*M_PI))*7;
    }

    if(k==20){x=home+(MIN(60,far)-home)*q;y=(t>0.20 && t<0.80)?8*sin(M_PI*(t-0.20)/0.60):0;pose=3;}
    if(k==21){x=home+(far-home)*q;y=3;pose=3;}
    if(k==22){x=home+(MIN(55,far)-home)*q;y=fabs(sin(t*12*M_PI))*3;pose=4;}
    x=MAX(home,MIN(far,x));

    self.adventureHero.pose=pose;
    self.adventureHero.frameIndex=frame;
    self.adventureHero.motionFlip =
        x<self.adventureLastX;

    [self.adventureHero setFrameOrigin:
        NSMakePoint(round(x),round(y))];

    self.tomato.adventureHidden=NO;
        self.tomato.bridgeOffset=x-home;
        self.tomato.bridgeLift=y;
        self.tomato.pose=pose;
        self.tomato.frameIndex=frame;
        self.tomato.needsDisplay=YES;

    self.adventureLastX=x;
    self.adventureCanvas.heroX=x;
    self.adventureCanvas.phase=t;
    if(k==20)self.adventureHero.hidden=(t>0.38 && t<0.62);
    if(k==22){
        self.adventureHero.hidden=YES;self.tomato.adventureHidden=NO;
        self.tomato.bridgeOffset=0;self.tomato.bridgeLift=0;
        self.tomato.fxActive=YES;self.tomato.fxMode=22;self.tomato.fxT=t;
        self.tomato.needsDisplay=YES;
    }


    self.adventureHero.needsDisplay=YES;
    self.adventureCanvas.needsDisplay=YES;
}


- (void)refresh {
    self.clock.stringValue =
        [NSString stringWithFormat:@"%02ld:%02ld",
        (long)(self.remaining/60),
        (long)(self.remaining%60)];

    self.line.progress =
        (double)self.remaining/self.duration;
    self.line.needsDisplay = YES;

    self.play.image = MicroRetroImage(self.running ? @"pause" : @"play");
}

- (void)stopTimer {
    [self lifeAccount];

    [self.timer invalidate];
    self.timer = nil;
    self.running = NO;
}

- (void)tick:(NSTimer *)timer {
    [self lifeAccount];
    if(self.running && !self.resting && self.lifeSeconds>=10800 && !self.lifeCelebrated){
        self.lifeCelebrated=YES;[self lifeSave];if(self.visible)[self lifeForce:22];
    }

    if (!self.running) return;

    self.remaining = MAX(0,(NSInteger)ceil(
        self.deadline.timeIntervalSinceNow));

    if (self.remaining == 0) {
        if(!self.resting){self.lifeCompleted++;[self lifeSave];}

        /* Silent completion: visual celebration only. */

        self.celebrateUntil =
            NSProcessInfo.processInfo.systemUptime+4;

        if (!self.resting) {
            self.resting = YES;
            self.duration = [self breakSeconds];
            self.remaining = [self breakSeconds];
            self.deadline =
                [NSDate dateWithTimeIntervalSinceNow:self.remaining];

            if(self.visible)
                [self lifeForce:24];

        } else {
            [self stopTimer];
            self.resting = NO;
            self.duration = [self focusSeconds];
            self.remaining = [self focusSeconds];
        }
    }
    [self refresh];
}

- (void)toggle:(id)sender {
    self.lifeLastAction=NSProcessInfo.processInfo.systemUptime;self.tomato.lifeScene=0;[self lifeAccount];

    if (self.running) {
        self.remaining = MAX(1,(NSInteger)ceil(
            self.deadline.timeIntervalSinceNow));
        [self stopTimer];
        self.paused = YES;
    } else {
        self.running = YES;
        self.paused = NO;
        self.deadline = [NSDate
            dateWithTimeIntervalSinceNow:self.remaining];

        self.timer = [NSTimer timerWithTimeInterval:1
            target:self selector:@selector(tick:)
            userInfo:nil repeats:YES];

        self.timer.tolerance = 0.1;

        [[NSRunLoop mainRunLoop] addTimer:self.timer
            forMode:NSRunLoopCommonModes];
    }
    [self refresh];
}

- (void)reset:(id)sender {
    self.lifeLastAction=NSProcessInfo.processInfo.systemUptime;self.tomato.lifeScene=0;

    [self stopTimer];
    self.resting = NO;
    self.paused = NO;
    self.celebrateUntil = 0;
    self.duration = [self focusSeconds];
    self.remaining = [self focusSeconds];
    [self refresh];
}

- (void)takeBreak:(id)sender {
    self.lifeLastAction=NSProcessInfo.processInfo.systemUptime;self.tomato.lifeScene=0;

    [self stopTimer];
    self.resting = YES;
    self.paused = NO;
    self.duration = [self breakSeconds];
    self.remaining = [self breakSeconds];
    [self toggle:nil];
}

- (void)animate:(NSTimer *)timer {
    if(self.lifeDragging || self.lifeStatsActive)return;
    [self lifeIdle];

    if (!self.adventureTimer) {
        double lifeNow =
            NSProcessInfo.processInfo.systemUptime;

        NSInteger mode = 0;

        if (self.running &&
            lifeNow >= self.celebrateUntil) {

            mode = self.resting ? 2 : 1;
        }

        if (self.tomato.routineMode != mode) {
            [self.tomato beginRoutineTransition];
            self.tomato.routineMode = mode;
            self.tomato.routineStart = lifeNow;
        }

        self.tomato.routineElapsed =
            lifeNow-self.tomato.routineStart;
    }

    if (self.adventureTimer) return;
    double now = NSProcessInfo.processInfo.systemUptime;

    self.tomato.pose =
        now<self.celebrateUntil ? 4 :
        self.paused ? 2 :
        self.resting ? 3 :
        self.running ? 1 : 0;

    self.tomato.frameIndex = (NSInteger)(now*6);
    self.tomato.needsDisplay = YES;
}

- (void)present {
    if (!self.visible) return;

    if (self.tbScreenMode) {
        [self tbCreateScreenPanel];
        [self.tbPanel orderFrontRegardless];
    } else if (self.tbTouchAvailable) {
        [self tbCreateTouchBar];
        [NSTouchBar presentSystemModalTouchBar:self.bar
            placement:0 systemTrayItemIdentifier:nil];
    }

    if (!self.animation) {
        self.animation = [NSTimer
            timerWithTimeInterval:1.0/6.0
            target:self selector:@selector(animate:)
            userInfo:nil repeats:YES];

        self.animation.tolerance = 0.025;

        [[NSRunLoop mainRunLoop]
            addTimer:self.animation
            forMode:NSRunLoopCommonModes];
    }
}

- (void)hide {
    [self lifeClearOverlay];self.tomato.lifeGestureToken++;self.tomato.lifeTapToken++;self.tomato.lifeDown=NO;self.tomato.lifeDirect=NO;

    self.adventureHero.lifeGestureToken++;
    self.adventureHero.lifeTapToken++;
    self.adventureHero.lifeDown = NO;
    [self.tomato.transitionTimer invalidate];
    self.tomato.transitionTimer = nil;
    self.tomato.transitionStart = 0;
    [self cancelAdventure];
    [self.animation invalidate];
    self.animation = nil;
    [self.tbPanel orderOut:nil];
    if (self.tbTouchAvailable && self.bar)
        [NSTouchBar dismissSystemModalTouchBar:self.bar];
}

- (void)switchApp:(NSNotification *)note {
    if (!self.tbScreenMode) [self present];
}

- (void)menuClick:(id)sender {
    if (NSApp.currentEvent.type == NSEventTypeRightMouseUp) {
        [self tbToggleVisibility:nil];
        return;
    }
    [self.status popUpStatusItemMenu:[self tbMenu]];
}

- (NSButton *)button:(NSString *)symbol
             action:(SEL)action
              frame:(NSRect)frame {
    NSImage *image = MicroRetroImage(symbol);

    NSButton *b = [NSButton buttonWithImage:image
        target:self action:action];
    b.frame = frame;
    b.bordered = NO;
    b.imageScaling = NSImageScaleNone;
    b.bezelStyle = NSBezelStyleTexturedRounded;
    b.contentTintColor = RGB(0xF2F2F2);
    return b;
}

- (NSTouchBarItem *)touchBar:(NSTouchBar *)bar
 makeItemForIdentifier:(NSString *)identifier {

    NSCustomTouchBarItem *item =
        [[NSCustomTouchBarItem alloc]
        initWithIdentifier:identifier];

    if ([identifier isEqualToString:@"esc"]) {
        self.tomato = [[TomatoView alloc]
            initWithFrame:NSMakeRect(0,0,44,30)];
        self.tomato.allowedTouchTypes =
            NSTouchTypeMaskDirect;
        __weak Pomodoro *weakPomodoro = self;

        self.tomato.adventureTap = ^{
            [weakPomodoro queueAdventure];
        };

        self.tomato.allowedTouchTypes =
            NSTouchTypeMaskDirect;

        self.tomato.lifeGesture=^(NSInteger kind, CGFloat dx){[weakPomodoro lifeGesture:kind delta:dx];};
        item.view = self.tomato;
        item.visibilityPriority = NSTouchBarItemPriorityHigh;
        [self.tomato.widthAnchor constraintEqualToConstant:44].active = YES;
        return item;
    }

    if (![identifier isEqualToString:@"main"])
        return nil;

    NSView *view = [[NSView alloc]
        initWithFrame:NSMakeRect(0,0,630,30)];

    

    self.clock = [NSTextField
        labelWithString:@"25:00"];
    self.clock.font = [NSFont
        monospacedDigitSystemFontOfSize:17
        weight:NSFontWeightMedium];
    self.clock.textColor = NSColor.whiteColor;
    self.clock.frame = NSMakeRect(5,10,110,20);

    self.line = [[LineView alloc]
        initWithFrame:NSMakeRect(5,5,525,3)];

    self.play = [self button:@"play.circle.fill"
        action:@selector(toggle:)
        frame:NSMakeRect(536,1,30,28)];

    NSButton *reset = [self button:@"arrow.clockwise.circle.fill"
        action:@selector(reset:)
        frame:NSMakeRect(567,1,30,28)];

    NSButton *rest = [self button:@"cup.and.saucer.fill"
        action:@selector(takeBreak:)
        frame:NSMakeRect(598,1,30,28)];

    NSTextField *credit = [NSTextField
        labelWithString:@"made by onur"];
    credit.font = [NSFont systemFontOfSize:7
        weight:NSFontWeightRegular];
    credit.textColor = [NSColor
        colorWithWhite:1.0 alpha:0.16];
    credit.alignment = NSTextAlignmentRight;
    credit.frame = NSMakeRect(0,0,72,10);

    
    [view addSubview:self.clock];
    [view addSubview:self.line];
    [view addSubview:self.play];
    [view addSubview:reset];
    [view addSubview:rest];
    [view addSubview:credit];

    self.adventureCanvas = [[AdventureCanvas alloc]
        initWithFrame:view.bounds];

    self.adventureCanvas.autoresizingMask =
        NSViewWidthSizable | NSViewHeightSizable;

    self.adventureHero = [[TomatoView alloc]
        initWithFrame:NSMakeRect(-34,0,38,30)];

    [self.adventureCanvas
        addSubview:self.adventureHero];

    self.adventureHero.allowedTouchTypes =
        NSTouchTypeMaskDirect;

    __weak Pomodoro *dragOwner = self;

    self.adventureHero.lifeGesture =
        ^(NSInteger kind, CGFloat dx) {
            [dragOwner lifeGesture:kind delta:dx];
        };

    [view addSubview:self.adventureCanvas
        positioned:NSWindowAbove relativeTo:nil];

    self.adventureCanvas.hidden = YES;

    for (NSView *v in @[self.clock, self.line,
                        self.play, reset, rest, credit]) {
        v.translatesAutoresizingMaskIntoConstraints = NO;
    }

    [view setContentHuggingPriority:1
        forOrientation:NSLayoutConstraintOrientationHorizontal];

    [NSLayoutConstraint activateConstraints:@[
        [view.heightAnchor constraintEqualToConstant:30],

        [self.clock.leadingAnchor
            constraintEqualToAnchor:view.leadingAnchor constant:4],
        [self.clock.bottomAnchor
            constraintEqualToAnchor:view.bottomAnchor constant:-9],
        [self.clock.heightAnchor constraintEqualToConstant:20],
        [self.clock.widthAnchor constraintEqualToConstant:110],

        [rest.trailingAnchor
            constraintEqualToAnchor:view.trailingAnchor],
        [rest.centerYAnchor
            constraintEqualToAnchor:view.centerYAnchor],
        [rest.widthAnchor constraintEqualToConstant:28],
        [rest.heightAnchor constraintEqualToConstant:28],

        [reset.trailingAnchor
            constraintEqualToAnchor:rest.leadingAnchor constant:-3],
        [reset.centerYAnchor
            constraintEqualToAnchor:view.centerYAnchor],
        [reset.widthAnchor constraintEqualToConstant:28],
        [reset.heightAnchor constraintEqualToConstant:28],

        [self.play.trailingAnchor
            constraintEqualToAnchor:reset.leadingAnchor constant:-3],
        [self.play.centerYAnchor
            constraintEqualToAnchor:view.centerYAnchor],
        [self.play.widthAnchor constraintEqualToConstant:28],
        [self.play.heightAnchor constraintEqualToConstant:28],

        [credit.trailingAnchor
            constraintEqualToAnchor:self.play.leadingAnchor constant:-12],
        [credit.topAnchor
            constraintEqualToAnchor:view.topAnchor constant:1],
        [credit.widthAnchor constraintEqualToConstant:72],
        [credit.heightAnchor constraintEqualToConstant:10],

        [self.line.leadingAnchor
            constraintEqualToAnchor:view.leadingAnchor constant:4],
        [self.line.trailingAnchor
            constraintEqualToAnchor:self.play.leadingAnchor constant:-10],
        [self.line.bottomAnchor
            constraintEqualToAnchor:view.bottomAnchor constant:-4],
        [self.line.heightAnchor constraintEqualToConstant:3],
        [self.line.widthAnchor
            constraintGreaterThanOrEqualToConstant:80]
    ]];

    item.view = view;
    [self refresh];
    return item;
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    self.lifeLastAction=NSProcessInfo.processInfo.systemUptime;[self lifeLoadDay];

    [[NSDistributedNotificationCenter defaultCenter]
        addObserver:self
        selector:@selector(triggerDJ:)
        name:@"local.pomodoro.playDJ"
        object:nil
        suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];

    [NSApp setActivationPolicy:
        NSApplicationActivationPolicyAccessory];

    self.tbTouchAvailable = NO;
    if (TBHardwareHasTouchBar()) {
        self.tbTouchAvailable = DFRSystemModalShowsCloseBoxWhenFrontMost != NULL && [NSTouchBar respondsToSelector:@selector(presentSystemModalTouchBar:placement:systemTrayItemIdentifier:)] && [NSTouchBar respondsToSelector:@selector(dismissSystemModalTouchBar:)];
        if (self.tbTouchAvailable) DFRSystemModalShowsCloseBoxWhenFrontMost(NO);
    }
    self.tbScreenMode = !self.tbTouchAvailable || [NSUserDefaults.standardUserDefaults boolForKey:@"TBScreenMode"];
    self.duration = [self focusSeconds];
    self.remaining = [self focusSeconds];
    self.visible = YES;
    if (!self.tbScreenMode) [self tbCreateTouchBar];

    self.status = [[NSStatusBar systemStatusBar]
        statusItemWithLength:NSVariableStatusItemLength];

    NSString *iconPath = [NSBundle.mainBundle pathForResource:@"MenuTomato" ofType:@"png"];
    NSImage *menuImage = [[NSImage alloc] initWithContentsOfFile:iconPath];
    menuImage.size = NSMakeSize(20,20);
    menuImage.template = NO;
    self.status.button.image = menuImage ?: [NSImage imageWithSystemSymbolName:@"timer" accessibilityDescription:@"TomatoBar"];
    self.status.button.toolTip = @"TomatoBar — click for display modes; right-click to show or hide";

    self.status.button.target = self;
    self.status.button.action = @selector(menuClick:);
    [self.status.button sendActionOn:
        NSEventMaskLeftMouseUp|NSEventMaskRightMouseUp];

    [[[NSWorkspace sharedWorkspace] notificationCenter]
        addObserver:self selector:@selector(switchApp:)
        name:NSWorkspaceDidActivateApplicationNotification
        object:nil];

    [self present];
    [self refresh];
}

- (void)applicationWillTerminate:(NSNotification *)note {
    [self stopTimer];
    [self hide];
}
@end

int main(int argc,const char *argv[]) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        static Pomodoro *delegate;
        delegate = [Pomodoro new];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
