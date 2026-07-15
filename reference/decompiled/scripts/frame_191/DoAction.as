_X = 0;
_Y = 0;
notifications = false;
playerPic.cacheAsBitmap = true;
masker.cacheAsBitmap = true;
playerPic.setMask(masker);
if(winner == "player1")
{
   showWin.gotoAndStop(1);
   playerPic._name = "one";
}
else
{
   showWin.gotoAndStop(2);
   playerPic._name = "two";
}
timer = 100;
onEnterFrame = function()
{
   watchMedals();
   if(timer == 0)
   {
      fade.play();
      fade.target = "mainMenu";
   }
};
if(tournament == true)
{
   if(p1Life > 0)
   {
      wasWin = true;
   }
   else
   {
      wasWin = false;
   }
}
else
{
   asWin = false;
   w;
}
if(p1Life < 0)
{
}
if(p2Life < 0)
{
}
p1HitAc = Math.round(p1PunchHit / p1Punch * 100);
if(p1HitAc <= 0)
{
   p1HitAc = 0;
}
p2HitAc = Math.round(p2PunchHit / p2Punch * 100);
if(p2HitAc <= 0)
{
   p2HitAc = 0;
}
p1HitAc2 = Math.round(p1KiHit / p1Ki * 100);
if(p1HitAc2 <= 0)
{
   p1HitAc2 = 0;
}
p2HitAc2 = Math.round(p2KiHit / p2Ki * 100);
if(p2HitAc2 <= 0)
{
   p2HitAc2 = 0;
}
trace(p1Life);
p1P = p1Punch;
p2P = p2Punch;
p1PHit = p1PunchHit;
p2PHit = p2PunchHit;
p1Pac = p1HitAc + "%";
p2Pac = p2HitAc + "%";
p1LifeS = " " + p1Life;
p2LifeS = "" + p2Life;
p1Var1 = p1Ki;
p1Var2 = p1KiHit;
p1Var3 = p1HitAc2 + "%";
p1Var4 = p1Specials;
p2Var1 = p2Ki;
p2Var2 = p2KiHit;
p2Var3 = p2HitAc2 + "%";
p2Var4 = p2Specials;
statsP1 = "PUNCHED: " + p1Punch + "<br>PUNCHES LANDED: " + p1PunchHit + "<br>PUNCH ACCURACY: " + p1HitAc + "%<br>KI SHOTS: " + p1Ki + "<br>KI HITS: " + p1KiHit + "<br>KI ACCURACY: " + p1HitAc2 + "%<br>SPECIALS USED: " + p1Specials + "<br>LIFE REMAINING: " + p1Life;
matchFinalScore = (p1Life - p2Life) * 1600 - (p1Punch + p1Ki) * 500;
if(gameMode == "single" and demoMode != true)
{
   matchScore.finalScore = matchFinalScore;
   matchScore.gotoAndStop(2);
}
if(demoMode != true and gameMode == "single")
{
   if(p1PunchHit == 1 and p1KiHit == 0 and p1KiHit == 0 and p2Life <= 0)
   {
      oneHitBlow = true;
   }
   if(p1Life > 80 and _root.p2dress >= 8)
   {
      monsterMash = true;
   }
   if(p1Life > 0 and p1Life <= 5)
   {
      medicalMarvel = true;
   }
   if(p1Life >= 100)
   {
      downInHistory = true;
   }
}
if(_root.gamesWon == undefined)
{
   _root.lastGamesWon = 0;
   _root.gamesWon = 0;
   _root.gamesLost = 0;
}
if(gameMode == "single" and demoMode != true)
{
   if(winner == "player1")
   {
      _root.lastGamesWon += 1;
      _root.gamesWon += 1;
   }
   else
   {
      _root.gamesLost += 1;
      _root.lastGamesWon = 0;
   }
}
ATTAKsaveddata = SharedObject.getLocal("ATTAKsave");
ATTAKsaveddata.data.currentStage = _root.currentStage;
ATTAKsaveddata.data.unlockedLevel = _root.unlockedLevel;
ATTAKsaveddata.data.lastGamesWon = _root.lastGamesWon;
ATTAKsaveddata.data.gamesWon = _root.gamesWon;
ATTAKsaveddata.data.gamesLost = _root.gamesLost;
_root.saveData();
