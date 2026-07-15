onClipEvent(enterFrame){
   if(_root.muted == true)
   {
      gotoAndStop(2);
   }
   else
   {
      gotoAndStop(1);
   }
}
