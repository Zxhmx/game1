function muteGame()
{
   if(muted == true)
   {
      fubar = new Sound(this);
      fubar.setVolume(100);
      muted = false;
   }
   else
   {
      fubar = new Sound(this);
      fubar.setVolume(0);
      muted = true;
   }
}
charsSelected = 0;
currentPlayer = 1;
p1dress = undefined;
p2dress = undefined;
onEnterFrame = function()
{
   if(fade._currentframe == 11)
   {
      if(currentPlayer == 2 and gameMode == "single")
      {
         fade.play();
         if(tournament != true)
         {
            fade.target = "levelSelect";
         }
         else
         {
            fade.target = "tournamentScreen";
         }
         p2dress = random(8) + 1;
      }
      else if(currentPlayer == 3 and _root.gameMode != "single")
      {
         fade.play();
         fade.target = "levelSelect";
      }
   }
};
trace(tournament);
