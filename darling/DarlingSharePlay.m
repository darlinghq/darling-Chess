/*
 * Copyright (C) 2026 Lubos Dolezel
 *
 * Stand-in for the SharePlay classes that Apple's Chess implements in Swift on top of GroupActivities, which
 * Darling does not provide. See Chess-Swift.h. A group session never becomes available, so none is joined, and
 * messages have nowhere to go.
 */

#import "Chess-Swift.h"

@implementation StartSelectionMessage
@end

@implementation EndSelectionMessage
@end

@implementation SharePlaySettingsMessage
@end

@implementation SharePlayBoardStateMessage

- (instancetype)initWithFen:(NSString *)fen holding:(NSString *)holding moves:(NSString *)moves numMoves:(int)numMoves
{
	if ((self = [super init])) {
		_fen = [fen copy];
		_holding = [holding copy];
		_moves = [moves copy];
		_numMoves = numMoves;
	}
	return self;
}

- (void)dealloc
{
	[_fen release];
	[_holding release];
	[_moves release];
	[super dealloc];
}

@end

@implementation MBCSharePlayManager

+ (MBCSharePlayManager *)sharedInstance
{
	static MBCSharePlayManager *manager;
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		manager = [[MBCSharePlayManager alloc] init];
	});
	return manager;
}

- (void)leaveSession
{
}

- (void)startSharingWithCompletionHandler:(void (^)(void))completionHandler
{
	if (completionHandler)
		completionHandler();
}

- (void)configureSharePlaySessionWithCompletionHandler:(void (^)(void))completionHandler
{
	if (completionHandler)
		completionHandler();
}

- (void)assignPlayerRole
{
}

- (void)sendStartSelectionMessageWithMessage:(StartSelectionMessage *)message
{
}

- (void)sendEndSelectionMessageWithMessage:(EndSelectionMessage *)message
{
}

- (void)sendTakeBackMessage
{
}

@end
