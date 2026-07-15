onClipEvent(enterFrame){
   if(_name != "kiBall" and _root.paused == false)
   {
      var adj = _X - target._x;
      var opp = _Y - target._y;
      var dist = Math.sqrt(opp * opp + adj * adj);
      if(dist < 50)
      {
      }
      var speedf = (_X - target._x) / (dist * 2 / speed);
      xspeed -= speedf;
      var speedf = (_Y - target._y) / (dist * 2 / speed);
      yspeed -= speedf;
      if(xspeed > maxSpeed || xspeed < - maxSpeed || yspeed > maxSpeed || yspeed < - maxSpeed)
      {
         xspeed *= 0.7;
         yspeed *= 0.7;
      }
      if(this.hitTest(target))
      {
         target.xspeed += xspeed;
         target.yspeed += yspeed - 5;
         _parent._parent.makeEBoom(_X,_Y);
         _parent._parent.makeHole(_X,_Y,true);
         target.cTimer += 15;
         target.ani.gotoAndPlay("hitSmall");
         target.life -= 1 + random(5);
         if(target._name == "player2")
         {
            _root.p1KiHit += 1;
         }
         else
         {
            _root.p2KiHit += 1;
         }
         removeMovieClip(this);
      }
      if(!_parent._parent.space.hitTest(_X * _root.scaleVar + _parent._parent.xOff,_Y * _root.scaleVar + _parent._parent.yOff,true))
      {
         _parent._parent.makeEBoom(_X,_Y);
         _parent._parent.makeHole(_X,_Y);
         removeMovieClip(this);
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
