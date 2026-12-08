/*
 * Copyright (C) 2026 Lubos Dolezel
 *
 * The Objective-C interface that Xcode generates from Apple's SharePlay Swift files (MBCSharePlayManager.swift,
 * MBCSharePlayMessages.swift, MBCSharePlayDelegates.swift) as "Chess-Swift.h". Darling has no GroupActivities, so
 * the build uses this header and DarlingSharePlay.m instead of the Swift sources: SharePlay is never eligible and
 * no session is ever joined. The selectors follow the names Swift gives these members when it exports them.
 */

#import <Foundation/Foundation.h>

@interface StartSelectionMessage : NSObject
@property (nonatomic) unsigned char square;
@end

@interface EndSelectionMessage : NSObject
@property (nonatomic) unsigned char square;
@property (nonatomic) BOOL animate;
@end

@interface SharePlaySettingsMessage : NSObject
@property (nonatomic) BOOL isPlayer;
@property (nonatomic) BOOL disconnecting;
@end

@interface SharePlayBoardStateMessage : NSObject
@property (nonatomic, copy) NSString *fen;
@property (nonatomic, copy) NSString *holding;
@property (nonatomic, copy) NSString *moves;
@property (nonatomic) int numMoves;
- (instancetype)initWithFen:(NSString *)fen holding:(NSString *)holding moves:(NSString *)moves numMoves:(int)numMoves;
@end

@protocol MBCSharePlayManagerBoardWindowDelegate <NSObject>
- (void)connectedToSharePlaySessionWithNumParticipants:(NSInteger)numParticipants;
- (void)receivedStartSelectionMessageWithMessage:(StartSelectionMessage *)message;
- (void)receivedEndSelectionMessageWithMessage:(EndSelectionMessage *)message;
- (void)sendNotificationForGameEnded;
- (SharePlayBoardStateMessage *)createBoardStateMessage;
- (void)receivedBoardStateMessageWithFen:(NSString *)fen moves:(NSString *)moves holding:(NSString *)holding;
- (void)sessionDidEnd;
- (void)receivedTakeBackMessage;
@end

@protocol MBCSharePlayConnectionDelegate <NSObject>
- (void)sharePlayConnectionEstablished;
- (void)sharePlayDidDisconnectSession:(SharePlaySettingsMessage *)message;
@end

@interface MBCSharePlayManager : NSObject
@property (nonatomic, assign) id<MBCSharePlayManagerBoardWindowDelegate> boardWindowDelegate;
@property (nonatomic, assign) id<MBCSharePlayConnectionDelegate> connectionDelegate;
@property (nonatomic) BOOL connected;
@property (nonatomic) NSInteger totalMoves;
+ (MBCSharePlayManager *)sharedInstance;
- (void)leaveSession;
- (void)startSharingWithCompletionHandler:(void (^)(void))completionHandler;
- (void)configureSharePlaySessionWithCompletionHandler:(void (^)(void))completionHandler;
- (void)assignPlayerRole;
- (void)sendStartSelectionMessageWithMessage:(StartSelectionMessage *)message;
- (void)sendEndSelectionMessageWithMessage:(EndSelectionMessage *)message;
- (void)sendTakeBackMessage;
@end
