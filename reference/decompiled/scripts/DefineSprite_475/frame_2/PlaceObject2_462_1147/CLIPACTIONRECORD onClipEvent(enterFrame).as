onClipEvent(enterFrame){
   if(awake == true)
   {
      speed = Math.sqrt(xspeed * xspeed + yspeed * yspeed);
      var holeSize = speed + _height / 3;
      if(!_parent.space.hitTest(_X * _root.scaleVar + _parent.xOff,(_Y + _height / 2) * _root.scaleVar + _parent.yOff,true))
      {
         if(yspeed > 0)
         {
            if(yspeed > makeHole)
            {
               _root.game.makeHole(_X,_Y,false,target.holeSize);
               xspeed *= mass;
               yspeed *= mass;
            }
            else
            {
               _Y = _Y - yspeed;
               yspeed = - yspeed * 0.5;
               _rotation = 0;
            }
         }
      }
      if(!_parent.space.hitTest(_X * _root.scaleVar + _parent.xOff,(_Y - _height / 2) * _root.scaleVar + _parent.yOff,true))
      {
         if(yspeed < 0)
         {
            if(yspeed < - makeHole)
            {
               _root.game.makeHole(_X,_Y,false,target.holeSize);
               xspeed *= mass;
               yspeed *= mass;
            }
            else
            {
               _Y = _Y - yspeed;
               yspeed = - yspeed * 0.5;
            }
         }
      }
      if(!_parent.space.hitTest((_X + _width / 2) * _root.scaleVar + _parent.xOff,(_Y + yspeed) * _root.scaleVar + _parent.yOff,true))
      {
         if(xspeed > 0)
         {
            if(xspeed > makeHole)
            {
               _root.game.makeHole(_X,_Y,false,target.holeSize);
               xspeed *= mass;
               yspeed *= mass;
            }
            else
            {
               _X = _X - yspeed;
               xspeed = - xspeed * 0.5;
            }
         }
      }
      if(!_parent.space.hitTest((_X - _width / 2) * _root.scaleVar + _parent.xOff,(_Y + yspeed) * _root.scaleVar + _parent.yOff,true))
      {
         if(xspeed < 0)
         {
            if(xspeed < - makeHole)
            {
               _root.game.makeHole(_X,_Y,false,target.holeSize);
               xspeed *= mass;
               yspeed *= mass;
            }
            else
            {
               _X = _X - xspeed;
               xspeed = - xspeed * 0.5;
            }
         }
      }
      yspeed += grav;
      xspeed *= 0.97;
      yspeed *= 0.97;
      _X = _X + xspeed;
      _Y = _Y + yspeed;
      _rotation = _rotation + xspeed * 2 / mass;
   }
   else if(_parent.space.hitTest(_X * _root.scaleVar + _parent.xOff,(_Y + _height / 2 + 5) * _root.scaleVar + _parent.yOff,true))
   {
      awake = true;
      awakeTimer = 0;
   }
   if(owner != false)
   {
      _X = owner._x + owner.xspeed;
      _Y = owner._y + owner.yspeed - _height;
      xspeed = 0;
      yspeed = 0;
   }
   if(target != false and held == true and owner != false and owner.punching == true)
   {
      awake = true;
      var xdist = owner._x - target._x;
      var ydist = owner._y - target._y;
      var dist = Math.sqrt(xdist * xdist + ydist * ydist);
      if(xdist < 0)
      {
         xdistTest = - xdist;
      }
      else
      {
         xdistTest = xdist;
      }
      if(ydist < 0)
      {
         ydistTest = - ydist;
      }
      else
      {
         ydistTest = ydist;
      }
      throwScale = 30 / Math.max(xdistTest,ydistTest);
      if(throwScale < 0)
      {
         throwScale *= - throwScale;
      }
      xspeed -= xdist * throwScale;
      var yadd = ydist / 10;
      yspeed -= ydist * throwScale;
      hitter = target;
      throwTimer = 30;
      held = false;
      target = false;
      owner = false;
   }
   if(throwTimer > 0)
   {
      throwTimer -= 1;
   }
   if(xspeed < 1 and xspeed > -1 and yspeed < 1 and yspeed > -1)
   {
      stillTimer += 1;
      awakeTimer += 1;
   }
   else
   {
      stillTimer = 0;
      awakeTimer = 0;
   }
   if(stillTimer > 20)
   {
      hitter = false;
   }
   if(hitter != false)
   {
      if(hitter.hitTest(this))
      {
         hitter.xspeed += xspeed * 2 * mass;
         hitter.yspeed += yspeed * 2 * mass;
         hitter.life -= speed / 3 * mass;
         xspeed *= 0.5;
         yspeed *= 0.5;
      }
   }
   if(awakeTimer > 10)
   {
      awake = false;
   }
   if(this.hitTest(_root.game.player1))
   {
      if(_root.game.player1.pickingUp == true and target == false and throwTimer == 0 and _root.game.player1.objAttached == false)
      {
         pickUpTimer += 1;
         if(pickUpTimer > 3)
         {
            owner = _root.game.player1;
            owner.objAttached = this;
         }
         if(_root.game.player1.ani._currentframe < 181 || _root.game.player1.ani._currentframe > 190)
         {
            _root.game.player1.ani.gotoAndPlay("pickUp");
         }
      }
   }
   else if(this.hitTest(_root.game.player2))
   {
      if(_root.game.player2.pickingUp == true and target == false and throwTimer == 0 and _root.game.player2.objAttached == false)
      {
         pickUpTimer += 1;
         if(pickUpTimer > 10)
         {
            owner = _root.game.player2;
            owner.objAttached = this;
         }
         if(_root.game.player2.ani._currentframe < 181 || _root.game.player2.ani._currentframe > 190)
         {
            _root.game.player2.ani.gotoAndPlay("pickUp");
         }
      }
   }
   else
   {
      pickUpTimer = 0;
   }
}
