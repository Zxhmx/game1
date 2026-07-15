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
selectedLevel = 1;
onEnterFrame = function()
{
};
