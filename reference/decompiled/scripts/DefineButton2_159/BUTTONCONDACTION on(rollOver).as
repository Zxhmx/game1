on(rollOver){
   _root.blackout.charPreview.gotoAndStop(8);
   if(_root.unlockedLevel >= 3)
   {
      _root.blackout.gotoAndStop(1);
   }
   else
   {
      _root.blackout.gotoAndStop(2);
   }
}
