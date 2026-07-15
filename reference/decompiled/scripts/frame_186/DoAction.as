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
   if(startTimer == 80 and fade._currentframe == 11)
   {
      if(currentStage <= 6)
      {
         fade.play();
         fade.target = "game";
      }
      else
      {
         fade.play();
         fade.target = "mainMenu";
         currentStage = 1;
      }
   }
};
if(wasWin == true)
{
   currentStage += 1;
}
if(currentStage <= 2)
{
   stagePreview.stage = "STAGE I";
   stagePreview.levelName = "METROPOLIS";
   stagePreview.levelPreview.gotoAndStop(1);
   if(currentStage == 1)
   {
      p2dress = 5;
   }
   else
   {
      p2dress = 4;
   }
   difficulty = 1;
   selectedLevel = 1;
}
if(currentStage >= 3)
{
   stagePreview.stage = "STAGE II";
   stagePreview.levelName = "CONSTRUCTION";
   stagePreview.levelPreview.gotoAndStop(2);
   if(currentStage == 3)
   {
      p2dress = 1;
   }
   else
   {
      p2dress = 2;
   }
   difficulty = 2;
   selectedLevel = 2;
}
if(currentStage >= 5)
{
   stagePreview.stage = "STAGE III";
   stagePreview.levelName = "DESERT";
   stagePreview.levelPreview.gotoAndStop(3);
   if(currentStage == 5)
   {
      p2dress = 7;
   }
   else
   {
      p2dress = 8;
   }
   difficulty = 3;
   selectedLevel = 3;
}
if(currentStage >= 7)
{
   stagePreview.gotoAndStop("win");
   _root.unlockedLevel += 1;
   startTimer = -100;
   currentStage = 8;
}
ATTAKsaveddata = SharedObject.getLocal("ATTAKsave");
ATTAKsaveddata.data.currentStage = _root.currentStage;
ATTAKsaveddata.data.unlockedLevel = _root.unlockedLevel;
if(currentStage == 8)
{
   ATTAKsaveddata.data.currentStage = 1;
}
