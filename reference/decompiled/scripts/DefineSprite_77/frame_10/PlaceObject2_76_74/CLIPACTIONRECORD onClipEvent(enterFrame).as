onClipEvent(enterFrame){
   if(selected == true)
   {
      gotoAndStop(2);
   }
   else
   {
      gotoAndStop(1);
   }
   _parent.findSym(this);
}
