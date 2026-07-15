onClipEvent(load){
   if(_name == "messageBox")
   {
      _alpha = 0;
   }
   else
   {
      _alpha = 100;
      life = 100;
   }
   scale = _root.game.width - _width;
   _xscale = 100 / _root.scaleVar;
   _yscale = _xscale;
}
