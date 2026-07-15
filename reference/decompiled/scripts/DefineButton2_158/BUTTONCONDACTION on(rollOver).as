on(rollOver){
   _root.blackout.charPreview.gotoAndStop(7);
   if(_root.unlockedLevel >= 2)
   {
      _root.blackout.gotoAndStop(1);
   }
   else
   {
      _root.blackout.gotoAndStop(2);
   }
}
