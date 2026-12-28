function scrApplyRoomViews(w, h) {
	//
	// scrApplyRoomViews(w, h)
	//
	// Re-bakes every room's OWN stored camera (room_set_view -> internally
	// room_set_camera) to the given w,h. This has to exist as its own
	// callable function, not just something oScreen/Create_0.gml does once
	// at startup - level rooms (rLoadLevel/rTutorial/rLevel/rLevel2/rLevel3)
	// get a brand new camera built from THEIR OWN stored room_set_view
	// config every single time they're (re)entered via room_goto, which is
	// constantly (every attempt is a fresh room entry in this game) - so a
	// LIVE view/port change via scrApplyScreenScale()/scrApplyBorderless()
	// (which only touch the CURRENTLY ACTIVE camera) silently got discarded
	// and reverted back to whatever w,h was baked in at startup the next
	// time a level was (re)entered (confirmed - WINDOW SIZE/FULLSCREEN/
	// BORDERLESS changes looked right in the room you changed them in, then
	// reverted to a stale/huge view the next level load).
	//
	// debug: only grows wview/hview (how much room-space the camera
	// captures) in the 5 freely-scrolling procedural levels - everywhere
	// else (menus/cutscenes/rOlmec's contained, scripted boss arena) keeps
	// the view at native 320x240 and centers it in the bigger window
	// (letterboxed) instead of stretching it to fill. Passing w=320,h=240
	// (as FULLSCREEN/BORDERLESS do) makes this a no-op distinction - every
	// room just ends up native, matching real FULLSCREEN's own behavior.
	var xp = floor((w - 320) / 2);
	var yp = floor((h - 240) / 2);

	// debug: skip whichever room is CURRENTLY ACTIVE - room_set_view()
	// destroys and replaces that room's stored camera, which would yank the
	// rug out from under whatever's actively rendering right now. The
	// caller's own live view_set_*/__view_set calls already handle the
	// current room correctly; this only needs to keep every OTHER room's
	// stored config in sync for the next time one of them is entered.
	if (room != rIntro) room_set_view(rIntro,0,true,0,0,320,240,xp,yp,320,240,128,0,-1,-1,oPDummy3);
	if (room != rCredits1) room_set_view(rCredits1,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rCredits2) room_set_view(rCredits2,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTitle) room_set_view(rTitle,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rHighscores) room_set_view(rHighscores,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rSun) room_set_view(rSun,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rMoon) room_set_view(rMoon,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rStars) room_set_view(rStars,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rLevelEditor) room_set_view(rLevelEditor,0,true,0,0,320,240,xp,yp,320,240,0,0,-1,-1,noone);
	if (room != rLoadLevel) room_set_view(rLoadLevel,0,true,0,0,w,h,0,0,w,h,128,96,-1,-1,oPlayer1);
	if (room != rTutorial) room_set_view(rTutorial,0,true,0,0,w,h,0,0,w,h,128,96,-1,-1,oPlayer1);
	if (room != rLevel) room_set_view(rLevel,0,true,0,0,w,h,0,0,w,h,128,96,-1,-1,oPlayer1);
	if (room != rLevel2) room_set_view(rLevel2,0,true,0,0,w,h,0,0,w,h,128,96,-1,-1,oPlayer1);
	if (room != rLevel3) room_set_view(rLevel3,0,true,0,0,w,h,0,0,w,h,128,96,-1,-1,oPlayer1);
	if (room != rOlmec) room_set_view(rOlmec,0,true,0,0,320,240,xp,yp,320,240,128,96,-1,-1,oPlayer1);
	if (room != rTransition1) room_set_view(rTransition1,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition1x) room_set_view(rTransition1x,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition2) room_set_view(rTransition2,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition2x) room_set_view(rTransition2x,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition3) room_set_view(rTransition3,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition3x) room_set_view(rTransition3x,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rTransition4) room_set_view(rTransition4,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rEnd) room_set_view(rEnd,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,oPDummy);
	if (room != rEnd2) room_set_view(rEnd2,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rEnd3) room_set_view(rEnd3,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
	if (room != rEndCustom) room_set_view(rEndCustom,0,true,0,0,320,240,xp,yp,320,240,0,0,0,0,noone);
}
