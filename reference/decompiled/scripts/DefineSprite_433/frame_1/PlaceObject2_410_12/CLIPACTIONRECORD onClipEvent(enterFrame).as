onClipEvent(enterFrame){
   if(_name != "rock" and _root.paused == false)
   {
      if(!_parent._parent.space.hitTest((_X + _width / 2) * _root.scaleVar + _parent._parent.xOff,_Y * _root.scaleVar + _parent._parent.yOff,true))
      {
         if(xspeed > 0)
         {
            xspeed = - xspeed * 0.7;
         }
      }
      if(!_parent._parent.space.hitTest((_X - _width / 2) * _root.scaleVar + _parent._parent.xOff,_Y * _root.scaleVar + _parent._parent.yOff,true))
      {
         if(xspeed < 0)
         {
            xspeed = - xspeed * 0.7;
         }
      }
      if(!_parent._parent.space.hitTest(_X * _root.scaleVar + _parent._parent.xOff,(_Y + _height / 2) * _root.scaleVar + _parent._parent.yOff,true))
      {
         if(yspeed > 0)
         {
            yspeed = - yspeed * 0.7;
         }
      }
      if(!_parent._parent.space.hitTest(_X * _root.scaleVar + _parent._parent.xOff,(_Y - _height / 2) * _root.scaleVar + _parent._parent.yOff,true))
      {
         if(yspeed < 0)
         {
            yspeed = - yspeed * 0.7;
         }
      }
      yspeed += grav;
      xspeed *= 0.97;
      yspeed *= 0.97;
      _X = _X + xspeed;
      _Y = _Y + yspeed;
      _rotation = _rotation + yspeed;
      life -= 1;
      if(life < 10)
      {
         _alpha = life * 10;
      }
      if(life < 0)
      {
         removeMovieClip(this);
      }
   }
}
