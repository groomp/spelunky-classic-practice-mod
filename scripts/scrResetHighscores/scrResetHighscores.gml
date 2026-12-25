function scrResetHighscores() {
	//
	// scrResetHighscores(type)
	//
	// Reset highscores.
	//

	/**********************************************************************************
	    Copyright (c) 2008, 2009 Derek Yu and Mossmouth, LLC
    
	    This file is part of Spelunky.

	    You can redistribute and/or modify Spelunky, including its source code, under
	    the terms of the Spelunky User License.

	    Spelunky is distributed in the hope that it will be entertaining and useful,
	    but WITHOUT WARRANTY.  Please see the Spelunky User License for more details.

	    The Spelunky User License should be available in "Game Information", which
	    can be found in the Resource Explorer, or as an external file called COPYING.
	    If not, please obtain a new copy of Spelunky from <http://spelunkyworld.com/>
    
	***********************************************************************************/

	ini_open("spelunky.ini")

	// debug: practice mod default - seed a fresh save as if every
	// completionist unlock had already been earned, instead of vanilla's
	// all-zeros. Each value here sits exactly at (or just past) the gold-
	// trophy/unlock threshold oHighscores/Create_0.gml, oTitle/Create_0.gml,
	// and oTunnelMan check:
	//   value1 (money) >=200000  -> gold money trophy + oXSun (Sun Room)
	//   value2 (time)  >0,<=600  -> gold time trophy + oXMoon (Moon Room)
	//   value3 (kills) >=120     -> gold kills trophy + oXStars (Stars Room)
	//   value4 (saves) >=8       -> gold saves trophy + oXChange (play as Damsel)
	//   all four at once together also unlocks oXChange2 (play as Tunnel Man)
	//   value8/value9 (tunnel1/tunnel2) ==0 -> both paid off, revealing the
	//     2-1 (always present) + 3-1 + 4-1 shortcuts in the hub room
	//   value10 (packed mini1/mini2/mini3) = 99/99/99 -> all three challenge
	//     rooms (Sun/Moon/Stars) shown at max score, i.e. completed
	ini_write_real("highscore","value1",200000)
	ini_write_real("highscore","value2",600)
	ini_write_real("highscore","value3",120)
	ini_write_real("highscore","value4",8)
	ini_write_real("highscore","value5",0)
	ini_write_real("highscore","value6",0)
	ini_write_real("highscore","value7",0)
	ini_write_real("highscore","value8",0)
	ini_write_real("highscore","value9",0)
	ini_write_real("highscore","value10",999999)

	ini_close()


}
