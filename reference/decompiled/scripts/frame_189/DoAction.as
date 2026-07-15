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
startTimer = 0;
onEnterFrame = function()
{
   startTimer += 1;
   if(startTimer == 40)
   {
      fade.play();
      fade.target = "game";
   }
};
