onClipEvent(enterFrame){
   if(_name != "skibomb" and _root.paused == false)
   {
      if(this.hitTest(target))
      {
         target.yspeed += yspeed / 2;
         _parent._parent.makeEBoom(_X,_Y);
         _parent._parent.makeHole(_X,_Y,true);
         target.cTimer += 10;
         target.ani.gotoAndPlay("hitSmall");
         target.life -= 1 + random(5);
         removeMovieClip(this);
      }
      if(!_parent._parent.space.hitTest(_X * _root.scaleVar + _parent._parent.xOff,_Y * _root.scaleVar + _parent._parent.yOff,true))
      {
         _parent._parent.makeEBoom(_X,_Y);
         _parent._parent.makeHole(_X,_Y,false,30);
         removeMovieClip(this);
      }
      _Y = _Y + yspeed;
   }
}
