if(ATTAKsaveddata.data.saved == null)
{
   _root.p1UpKey = 38;
   _root.p1DownKey = 40;
   _root.p1LeftKey = 37;
   _root.p1RightKey = 39;
   _root.p1ShootKey = 188;
   _root.p1PunchKey = 190;
   _root.p1ThrowKey = 191;
   _root.p2UpKey = 87;
   _root.p2DownKey = 83;
   _root.p2LeftKey = 65;
   _root.p2RightKey = 68;
   _root.p2ShootKey = 50;
   _root.p2PunchKey = 49;
   _root.p2ThrowKey = 51;
   currentStage = 1;
   unlockedLevel = 0;
   _root.lastGamesWon = 0;
   _root.gamesWon = 0;
   _root.gamesLost = 0;
}
else
{
   _root.p1UpKey = ATTAKsaveddata.data.p1UpKey;
   _root.p1DownKey = ATTAKsaveddata.data.p1DownKey;
   _root.p1LeftKey = ATTAKsaveddata.data.p1LeftKey;
   _root.p1RightKey = ATTAKsaveddata.data.p1RightKey;
   _root.p1ShootKey = ATTAKsaveddata.data.p1ShootKey;
   _root.p1PunchKey = ATTAKsaveddata.data.p1PunchKey;
   _root.p1ThrowKey = ATTAKsaveddata.data.p1ThrowKey;
   _root.p2UpKey = ATTAKsaveddata.data.p2UpKey;
   _root.p2DownKey = ATTAKsaveddata.data.p2DownKey;
   _root.p2LeftKey = ATTAKsaveddata.data.p2LeftKey;
   _root.p2RightKey = ATTAKsaveddata.data.p2RightKey;
   _root.p2ShootKey = ATTAKsaveddata.data.p2ShootKey;
   _root.p2PunchKey = ATTAKsaveddata.data.p2PunchKey;
   _root.p2ThrowKey = ATTAKsaveddata.data.p2ThrowKey;
   _root.currentStage = ATTAKsaveddata.data.currentStage;
   _root.unlockedLevel = ATTAKsaveddata.data.unlockedLevel;
   _root.lastGamesWon = ATTAKsaveddata.data.lastGamesWon;
   _root.gamesWon = ATTAKsaveddata.data.gamesWon;
   _root.gamesLost = ATTAKsaveddata.data.gamesLost;
   notifications = false;
}
stop();
fader.target = "mainMenu";
fader.gotoAndPlay(12);
