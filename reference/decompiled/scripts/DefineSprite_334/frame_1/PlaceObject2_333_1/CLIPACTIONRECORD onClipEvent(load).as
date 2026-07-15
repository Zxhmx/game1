onClipEvent(load){
   if(_parent._parent._parent._name == "ani")
   {
      gotoAndStop(_parent._parent._parent._parent.dress);
   }
   else
   {
      gotoAndStop(_parent._parent._parent.dress);
   }
}
