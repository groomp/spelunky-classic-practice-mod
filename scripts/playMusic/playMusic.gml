function playMusic(argument0, argument1) {
	if (global.music and not SS_IsSoundPlaying(argument0))
	{
	    if (argument1){
	        //show_debug_message("playing");
	        global.currentMusicInstance = SS_LoopMusic(argument0); //LoopSound
	    }else{
	        global.currentMusicInstance = SS_LoopMusic(argument0); //PlaySound
	    }
	    // debug: SAVE STATE/LOAD STATE music restore (scrSaveState.gml/
	    // scrLoadState.gml) needs to know what's actually playing right now
	    global.currentMusicAsset = argument0;
	    // debug: a track starting now should already match the current
	    // GAME SPEED mod setting, not wait for the next time it changes
	    scrApplyMusicPitch();
	}else{
	    //show_debug_message("ALREADY playing");
	}


}
