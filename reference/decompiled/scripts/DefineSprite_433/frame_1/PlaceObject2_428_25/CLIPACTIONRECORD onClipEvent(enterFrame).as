onClipEvent(enterFrame){
   _xscale = 100 / _root.scaleVar;
   _yscale = _xscale;
   life -= 1;
   if(life < 10 and life > 0)
   {
      _alpha = life * 10;
   }
   if(life <= 0)
   {
      _alpha = 0;
   }
   if(_alpha < 10 and _name != "messageBox")
   {
      removeMovieClip(this);
   }
   if(target != undefined)
   {
      _X = target._x;
      _Y = target._y;
   }
}
