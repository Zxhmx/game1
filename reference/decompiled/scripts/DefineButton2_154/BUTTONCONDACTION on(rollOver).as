on(rollOver){
   _root.blackout.charPreview.gotoAndStop(4);
   if(_root.unlockedLevel >= 1)
   {
      _root.blackout.gotoAndStop(1);
   }
   else
   {
      _root.blackout.gotoAndStop(2);
   }
}
