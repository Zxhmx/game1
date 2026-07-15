onClipEvent(enterFrame){
   if(_name != "kiBallc" and _root.paused == false)
   {
      var adj = _X - target._x;
      var opp = _Y - target._y;
      var dist = Math.sqrt(opp * opp + adj * adj);
      if(dist < 50)
      {
      }
      var speedf = (_X - target._x) / (dist * 1);
      xspeed -= speedf;
      var speedf = (_Y - target._y) / (dist * 1);
      yspeed -= speedf;
      if(xspeed > maxSpeed || xspeed < - maxSpeed || yspeed > maxSpeed || yspeed < - maxSpeed)
      {
         xspeed *= 0.7;
         yspeed *= 0.7;
      }
      if(this.hitTest(target))
      {
         target.xspeed += xspeed * 2;
         target.yspeed += yspeed * 2;
         _parent._parent.makeEBoomb(_X,_Y);
         _parent._parent.makeHole(_X,_Y,true);
         target.cTimer += 15;
         target.ani.gotoAndPlay("hitBig");
         target.life -= 5 + random(14);
         removeMovieClip(this);
      }
      if(!_parent._parent.space.hitTest(_X * _root.scaleVar + _parent._parent.xOff,_Y * _root.scaleVar + _parent._parent.yOff,true))
      {
         _parent._parent.makeEBoomb(_X,_Y);
         _parent._parent.makeHole(_X,_Y,false,50);
         life -= random(10);
         if(life < 0)
         {
            removeMovieClip(this);
         }
      }
      _X = _X + xspeed;
      _Y = _Y + yspeed;
      var adjside = _X - (_X + xspeed);
      var oppside = -1 * (_Y - (_Y + yspeed));
      var dist = Math.sqrt(opp * opp + adj * adj);
      var angle = Math.atan2(oppside,adjside);
      angle = angle / 3.141592653589793 * 180;
      _rotation = -1 * angle - 180;
      _root.motionBlur(this,0.3);
   }
}
