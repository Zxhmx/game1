function init(target)
{
   target.xspeed = 0;
   target.yspeed = 0;
   target.jumpPower = 0;
   if(target._xscale > 0)
   {
      target.scaleW = target._xscale;
   }
   else
   {
      target.scaleW = - target._xscale;
   }
   target.concious = true;
   target.cTimer = 0;
   target.life = 100;
   target.punchTimer = 0;
   target.kiTimer = 0;
   target.kiLevel = 30;
   target.kiMax = 30;
   target.dash = 50;
   target.ai = false;
   target.objAttached = false;
   if(target == player1)
   {
      target.moveC = _root.p1dress;
   }
   else
   {
      target.moveC = _root.p2dress;
   }
}
function makeHole(xpos, ypos, checkD, hsize)
{
   if(checkD != true)
   {
      _root.holeId += 1;
      duplicateMovieClip(space.holes.hole,"hole" + _root.holeId,16384 + (1 + _root.holeId));
      space.holes["hole" + _root.holeId]._x = xpos;
      space.holes["hole" + _root.holeId]._y = ypos;
      if(hsize != undefined)
      {
         space.holes["hole" + _root.holeId]._width = hsize;
         space.holes["hole" + _root.holeId]._height = space.holes["hole" + _root.holeId]._width;
      }
      makeRocks(xpos,ypos);
   }
   if(_root.highGraphics == true)
   {
      effects.trailId += 1;
      duplicateMovieClip(effects.smokeHole,"trail" + effects.trailId,16384 + (1 + effects.trailId));
      effects["trail" + effects.trailId]._x = xpos;
      effects["trail" + effects.trailId]._y = ypos;
   }
}
function makeMessageBox(xpos, ypos, messageText, iconB, target)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.messageBox,"trail" + effects.trailId,16384 + (1 + effects.trailId));
   effects["trail" + effects.trailId]._x = xpos;
   effects["trail" + effects.trailId]._y = ypos;
   effects["trail" + effects.trailId].message.text = messageText;
   effects["trail" + effects.trailId].buttonBox.gotoAndStop(iconB);
   effects["trail" + effects.trailId].target = target;
}
function makeTrail(xpos, ypos, target)
{
   if(_root.highGraphics == true)
   {
      effects.trailId += 1;
      duplicateMovieClip(effects.trail,"trail" + effects.trailId,16384 + (1 + effects.trailId));
      effects["trail" + effects.trailId]._x = xpos - 4;
      effects["trail" + effects.trailId]._y = ypos;
      effects["trail" + effects.trailId].target = target;
   }
}
function makeKiBall(target, owner, xoff, yoff, superM)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.kiBall,"kiBall" + effects.trailId,16384 + (1 + effects.trailId));
   effects["kiBall" + effects.trailId]._x = owner._x + owner._xscale;
   effects["kiBall" + effects.trailId]._y = owner._y;
   effects["kiBall" + effects.trailId].xspeed = owner.xspeed * 0.5;
   effects["kiBall" + effects.trailId].yspeed = owner.yspeed * 0.5;
   if(xoff != undefined)
   {
      effects["kiBall" + effects.trailId]._x += xoff;
      effects["kiBall" + effects.trailId]._y += yoff;
      effects["kiBall" + effects.trailId].xspeed += xoff / 3;
      effects["kiBall" + effects.trailId].yspeed += yoff / 3;
   }
   if(superM == true)
   {
      effects["kiBall" + effects.trailId].speed = 1.7;
   }
   else
   {
      effects["kiBall" + effects.trailId].speed = 1;
   }
   effects["kiBall" + effects.trailId].target = target;
   effects["kiBall" + effects.trailId].owner = owner;
}
function makeKiBallb(target, owner)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.kiBallb,"kiBallb" + effects.trailId,16384 + (1 + effects.trailId));
   effects["kiBallb" + effects.trailId]._x = owner._x + owner._xscale;
   effects["kiBallb" + effects.trailId]._y = owner._y;
   effects["kiBallb" + effects.trailId].xspeed = owner.xspeed * 0.5;
   effects["kiBallb" + effects.trailId].yspeed = owner.yspeed * 0.5;
   effects["kiBallb" + effects.trailId].target = target;
   effects["kiBallb" + effects.trailId].owner = owner;
}
function makeKiBallc(target, owner)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.kiBallc,"kiBallb" + effects.trailId,16384 + (1 + effects.trailId));
   effects["kiBallb" + effects.trailId]._x = owner._x + owner._xscale;
   effects["kiBallb" + effects.trailId]._y = owner._y;
   effects["kiBallb" + effects.trailId].xspeed = owner.xspeed * 0.5;
   effects["kiBallb" + effects.trailId].yspeed = owner.yspeed * 0.5;
   effects["kiBallb" + effects.trailId].target = target;
   effects["kiBallb" + effects.trailId].owner = owner;
}
function makeSkiBomb(target)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.skibomb,"skibomb" + effects.trailId,16384 + (1 + effects.trailId));
   effects["skibomb" + effects.trailId].target = target;
}
function makeCharge(target)
{
   effects.trailId += 1;
   duplicateMovieClip(effects.charge,"charge" + effects.trailId,16384 + (1 + effects.trailId));
   effects["charge" + effects.trailId]._x = target._x;
   effects["charge" + effects.trailId]._y = target._y;
}
function makeEBoom(xpos, ypos)
{
   effects.expId += 1;
   duplicateMovieClip(effects.eBoom,"eBoom" + effects.expId,16384 + (1 + effects.expId));
   effects["eBoom" + effects.expId]._x = xpos;
   effects["eBoom" + effects.expId]._y = ypos;
}
function makeEBoomb(xpos, ypos)
{
   effects.expId += 1;
   duplicateMovieClip(effects.eBoomb,"eBoomb" + effects.expId,16384 + (1 + effects.expId));
   effects["eBoomb" + effects.expId]._x = xpos;
   effects["eBoomb" + effects.expId]._y = ypos;
}
function makeRocks(xpos, ypos)
{
   if(_root.highGraphics == true)
   {
      i = 1;
      while(i < 3)
      {
         effects.rockId += 1;
         duplicateMovieClip(effects.rock,"rock" + effects.rockId,16384 + (1 + effects.rockId));
         effects["rock" + effects.rockId]._x = xpos;
         effects["rock" + effects.rockId]._y = ypos;
         i += 1;
      }
   }
}
function checkPenDynamic(target, wall, checks, step, xpadding, ypadding, way)
{
   var _loc8_ = target._x + xpadding;
   var _loc7_ = target._y + ypadding;
   var _loc5_ = false;
   var _loc6_ = 0;
   i = 1;
   var _loc3_;
   var _loc2_;
   while(i <= checks)
   {
      if(way == "hor")
      {
         _loc3_ = step * i;
         _loc2_ = 0;
      }
      else
      {
         _loc2_ = step * i;
         _loc3_ = 0;
      }
      if(_loc5_ == false)
      {
         if(wall.hitTest((_loc8_ - _loc3_) * _root.scaleVar + xOff,(_loc7_ - _loc2_) * _root.scaleVar + yOff,true))
         {
            _loc6_ = i * step;
            _loc5_ = true;
         }
      }
      i += 1;
   }
   target.pen = _loc6_;
}
function moveObj(target)
{
   target.speed = Math.sqrt(target.xspeed * target.xspeed + target.yspeed * target.yspeed);
   target.holeSize = 15 + target.speed * 1.4;
   if(target.life < 0)
   {
      target.cTimer = 100;
   }
   if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + target._height / 2) * _root.scaleVar + yOff,true))
   {
      if(target.yspeed > breakY * 1.3)
      {
         makeHole(target._x,target._y,false,target.holeSize);
         if(target.concious == false)
         {
            target.life -= target.yspeed / 8;
         }
         target.xspeed *= 0.9;
         target.yspeed *= 0.9;
      }
      else
      {
         checkPenDynamic(target,space,80,0.4,0,target._height / 2,"vert");
         target._y -= target.pen;
         target.yspeed -= target.pen / 2;
      }
   }
   target.yspeed += grav;
   if(!space.hitTest((target._x + target._width / 2) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
   {
      if(target.xspeed > 0)
      {
         if(target.xspeed > breakX)
         {
            makeHole(target._x,target._y,false,target.holeSize);
            if(target.concious == false)
            {
               target.life -= target.yspeed / 8;
            }
            target.xspeed *= 0.9;
            target.yspeed *= 0.9;
         }
         else
         {
            target._x -= target.xspeed;
            target.xspeed = - target.xspeed * 0.5;
         }
      }
   }
   if(!space.hitTest((target._x - target._width / 2) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
   {
      if(target.xspeed < 0)
      {
         if(target.xspeed < - breakX)
         {
            makeHole(target._x,target._y,false,target.holeSize);
            if(target.concious == false)
            {
               target.life += target.xspeed / 8;
            }
            target.xspeed *= 0.9;
            target.yspeed *= 0.9;
         }
         else
         {
            target._x += target.xspeed;
            target.xspeed = - target.xspeed * 0.5;
         }
      }
   }
   if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y - target._height / 2) * _root.scaleVar + yOff,true))
   {
      if(target.yspeed < 0)
      {
         if(target.yspeed < - breakY)
         {
            makeHole(target._x,target._y,false,target.holeSize);
            if(target.concious == false)
            {
               target.life += target.yspeed / 8;
            }
            target.xspeed *= 0.9;
            target.yspeed *= 0.9;
         }
         else
         {
            target._y += target.yspeed;
            target.yspeed = - target.yspeed * 0.5;
         }
      }
   }
   if(!space.hitTest(target._x * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
   {
      makeHole(target._x,target._y,false,target.holeSize);
      target.xspeed *= 0.5;
      target.yspeed *= 0.5;
   }
   target.xspeed *= 0.97;
   target.yspeed *= 0.97;
   target._x += target.xspeed;
   target._y += target.yspeed;
   if(target.concious == true)
   {
      if(target.xspeed < 0.5 and target.xspeed > -0.5 and target.ani._currentframe > 138 and target.ani._currentframe < 151)
      {
         target.ani.gotoAndPlay(1);
      }
      if(target.ani._currentframe < 34 and target.yspeed > 2)
      {
         if(space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
         {
            target.ani.gotoAndPlay("enterFall");
         }
      }
      if(target.ani._currentframe > 93 and target.ani._currentframe < 103)
      {
         if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
         {
            target.ani.gotoAndPlay("exitFall");
         }
      }
      if(target.ani._currentframe > 126 and target.ani._currentframe < 135)
      {
         target.ani.gotoAndPlay("exitHitFly");
      }
   }
   else if(target.xspeed < 3 and target.xspeed > -3 and target.yspeed > -3 and target.yspeed < 3)
   {
      if(target.ani._currentframe > 126 and target.ani._currentframe < 135)
      {
         target.ani.gotoAndPlay("exitHitFly");
      }
   }
   else
   {
      makeTrail(target._x,target._y,target);
   }
   if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
   {
      target.xspeed *= 0.95;
   }
   _root.motionBlur(target,0.3);
   if(target.cTimer > 0)
   {
      target.cTimer -= 1;
      target.concious = false;
   }
   else
   {
      target.concious = true;
   }
   if(target.punchTimer > 0)
   {
      target.punchTimer -= 1;
   }
   if(target.kiTimer > 0)
   {
      target.kiTimer -= 1;
   }
   if(target.flying == true)
   {
      makeTrail(target._x,target._y,target);
      target._rotation = target.xspeed * 6;
      target.spinBack = target._rotation;
   }
   else if(target._rotation > 1 || target._rotation < -1)
   {
      target._rotation -= target.spinBack / 5;
   }
   else
   {
      target._rotation = 0;
   }
   if(target.flying == true and target.yspeed > 0)
   {
      target.flying = false;
   }
   if(target.kiLevel < target.kiMax)
   {
      target.kiLevel += target.kiMax / 500;
   }
   if(target._y < roof and target.yspeed < 0)
   {
      if(target.yspeed < -20)
      {
         target.yspeed += 10;
      }
      target.yspeed += 2;
   }
   if(target._y > floor and target.yspeed > 2)
   {
      if(target.yspeed > 20)
      {
         target.yspeed -= 10;
      }
      target.yspeed -= 2;
   }
   if(target.life <= 0 and target.life != undefined)
   {
      if(target.ani._currentframe < 169 || target.ani._currentframe > 175)
      {
         target.ani.gotoAndPlay("death");
      }
      if(space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
      {
         target._rotation += target.xspeed / 2;
      }
      else
      {
         target._rotation = 0;
      }
   }
   if(target.kiLevel > target.kiMax)
   {
      target.kiLevel = target.kiMax;
   }
}
function teleport(target, movement)
{
   target.kiLevel -= 3;
   makeCharge(target);
   target._x += movement;
}
function playerControls(target, enemy, upKey, leftKey, rightKey, shootKey, punchKey, throwKey, downKey)
{
   var _loc5_;
   var _loc4_;
   if(target.concious == true)
   {
      if(Key.isDown(downKey) and target.ai == false || target.downKey == true and target.ai == true)
      {
         if(target.objAttached == false)
         {
            if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + target._height / 2 + 5) * _root.scaleVar + yOff,true))
            {
               if(target.ani._currentframe < 176 || target.ani._currentframe > 180)
               {
                  target.ani.gotoAndPlay("chargeKi");
               }
               if(target.kiLevel < target.kiMax and target.ani._currentframe == 180)
               {
                  target.kiLevel += target.kiMax / 100;
               }
               if(target.concious == true)
               {
                  target.xspeed = 0;
                  target.yspeed = 0;
               }
            }
         }
         target.pickingUp = true;
      }
      else
      {
         if(target.ani._currentframe == 180)
         {
            target.ani.gotoAndPlay("idle");
         }
         target.pickingUp = false;
      }
      if(Key.isDown(shootKey) and target.ai == false || target.shootKey == true and target.ai == true)
      {
         if(target.kiTimer == 0 and target.kiLevel >= 5)
         {
            target.kiLevel -= 5;
            _loc5_ = 1 + random(2);
            if(_loc5_ == 1)
            {
               target.ani.gotoAndPlay("punchRight");
            }
            else
            {
               target.ani.gotoAndPlay("punchLeft");
            }
            makeKiBall(enemy,target);
            target.kiTimer = 5;
            if(target._name == "player1")
            {
               _root.p1Ki += 1;
            }
            else
            {
               _root.p2Ki += 1;
            }
         }
      }
      if(Key.isDown(throwKey) and target.ai == false || target.throwKey == true and target.ai == true)
      {
         if(target.moveC == 0)
         {
            if(target.punchTimer == 0)
            {
               if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
               {
                  if(target.hitTest(enemy))
                  {
                     enemy.yspeed -= 30 + (- target.yspeed * 2);
                     enemy.ani.gotoAndPlay("hitSmall");
                     enemy.cTimer = 35;
                     target.cTimer = 5;
                     if(target._name == "player1")
                     {
                        _root.p1Specials += 1;
                     }
                     else
                     {
                        _root.p2Specials += 1;
                     }
                  }
               }
               target.punchTimer = 30;
            }
         }
         else if(target.moveC == 5)
         {
            if(target.kiTimer == 0 and target.kiLevel >= 10)
            {
               target.kiLevel -= 10;
               _loc5_ = 1 + random(2);
               if(_loc5_ == 1)
               {
                  target.ani.gotoAndPlay("punchRight");
               }
               else
               {
                  target.ani.gotoAndPlay("punchLeft");
               }
               makeKiBallb(enemy,target);
               target.kiTimer = 5;
               if(target._name == "player1")
               {
                  _root.p1Specials += 1;
               }
               else
               {
                  _root.p2Specials += 1;
               }
            }
         }
         else if(target.moveC == 7)
         {
            if(target.kiTimer == 0 and target.kiLevel >= 30)
            {
               target.kiLevel -= 30;
               _loc5_ = 1 + random(2);
               if(_loc5_ == 1)
               {
                  target.ani.gotoAndPlay("punchRight");
               }
               else
               {
                  target.ani.gotoAndPlay("punchLeft");
               }
               makeKiBallc(enemy,target);
               target.kiTimer = 5;
               if(target._name == "player1")
               {
                  _root.p1Specials += 1;
               }
               else
               {
                  _root.p2Specials += 1;
               }
            }
         }
         else if(target.moveC == 8)
         {
            if(target.kiTimer == 0 and target.kiLevel >= 15)
            {
               if(target.hitTest(enemy))
               {
                  if(target == player1 and _root.demoMode != true)
                  {
                     _root.gozSpecial = true;
                  }
                  target.kiLevel -= 15;
                  enemy.flying = true;
                  makeEBoom(target._x,target._y);
                  enemy.yspeed += 60 + (- target.yspeed * 2);
                  enemy.ani.gotoAndPlay("hitSmall");
                  enemy.cTimer = 35;
                  target.cTimer = 5;
                  if(target._name == "player1")
                  {
                     _root.p1Specials += 1;
                  }
                  else
                  {
                     _root.p2Specials += 1;
                  }
               }
               target.punchTimer = 30;
            }
         }
         else if(target.moveC == 1)
         {
            if(target.kiTimer == 0 and target.kiLevel >= 30)
            {
               target.kiLevel -= 30;
               _loc5_ = 1 + random(2);
               if(_loc5_ == 1)
               {
                  target.ani.gotoAndPlay("punchRight");
               }
               else
               {
                  target.ani.gotoAndPlay("punchLeft");
               }
               i = 1;
               while(i <= 8)
               {
                  makeSkiBomb(enemy);
                  i += 1;
               }
               target.kiTimer = 10;
               if(target._name == "player1")
               {
                  _root.p1Specials += 1;
               }
               else
               {
                  _root.p2Specials += 1;
               }
            }
         }
         else if(target.moveC == 2)
         {
            if(target.kiTimer == 0 and target.kiLevel >= 30)
            {
               target.kiLevel -= 30;
               _loc5_ = 1 + random(2);
               if(_loc5_ == 1)
               {
                  target.ani.gotoAndPlay("punchRight");
               }
               else
               {
                  target.ani.gotoAndPlay("punchLeft");
               }
               i = 1;
               while(i <= 8)
               {
                  makeKiBall(enemy,target,-20 + random(40),-20 + random(40),true);
                  if(target._name == "player1")
                  {
                     _root.p1Ki += 1;
                  }
                  else
                  {
                     _root.p2Ki += 1;
                  }
                  i += 1;
               }
               target.kiTimer = 10;
               if(target._name == "player1")
               {
                  _root.p1Specials += 1;
               }
               else
               {
                  _root.p2Specials += 1;
               }
            }
         }
         else if(target.moveC == 4)
         {
            _loc4_ = 30;
            if(target.xspeed < _loc4_ and target.yspeed < _loc4_ and target.xspeed > - _loc4_ and target.yspeed > - _loc4_)
            {
               if(target.kiLevel >= 1)
               {
                  target.kiLevel -= 1;
                  target.xspeed *= 1.2;
                  target.yspeed *= 1.2;
                  if(target._name == "player1" and target.superSpeed == false)
                  {
                     _root.p1Specials += 1;
                  }
                  else if(target.superSpeed == false)
                  {
                     _root.p2Specials += 1;
                  }
                  target.superSpeed = true;
               }
               else
               {
                  target.superSpeed = false;
               }
            }
         }
      }
      else
      {
         target.superSpeed = false;
      }
      if(Key.isDown(punchKey) and target.ai == false || target.punchKey == true and target.ai == true)
      {
         target.punching = true;
         if(target.punchTimer == 0)
         {
            if(target.objAttached == false)
            {
               if(space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
               {
                  target.ani.gotoAndPlay("fallAttack");
                  if(target._name == "player1")
                  {
                     _root.p1Punch += 1;
                  }
                  else
                  {
                     _root.p2Punch += 1;
                  }
               }
               else
               {
                  _loc5_ = 1 + random(2);
                  if(_loc5_ == 1)
                  {
                     target.ani.gotoAndPlay("punchRight");
                  }
                  else
                  {
                     target.ani.gotoAndPlay("punchLeft");
                  }
                  if(target._name == "player1")
                  {
                     _root.p1Punch += 1;
                  }
                  else
                  {
                     _root.p2Punch += 1;
                  }
               }
               target.punchTimer = 10;
            }
            else if(target.objAttached.held == true)
            {
               _loc5_ = 1 + random(2);
               if(_loc5_ == 1)
               {
                  target.ani.gotoAndPlay("punchRight");
               }
               else
               {
                  target.ani.gotoAndPlay("punchLeft");
               }
               target.objAttached.target = enemy;
               target.objAttached = false;
            }
         }
      }
      else
      {
         target.punching = false;
         if(target.objAttached != false)
         {
            target.objAttached.held = true;
         }
      }
      if(target.ani._currentframe > 33 and target.ani._currentframe < 63 || target.ani._currentframe > 159 and target.ani._currentframe < 169)
      {
         if(target.hitTest(enemy))
         {
            if(target._y > 850 and _root.demoMode != true)
            {
               _root.minersStrike = true;
            }
            if(target.superSpeed == true and target == player1 and _root.demoMode != true)
            {
               _root.flyingBullet = true;
            }
            if(target._xscale > 0 and enemy._x > target._x - 6 || target._xscale < 0 and enemy._x < target._x + 6)
            {
               enemy.yspeed -= target.jumpPower * 2 + (- target.yspeed * 2);
               target.jumpPower = 0;
               enemy.xspeed += target._xscale + target.xspeed;
               enemy.ani.gotoAndPlay("hitBig");
               enemy._xscale = - target._xscale;
               if(enemy.cTimer < 15)
               {
                  if(target._name == "player1")
                  {
                     _root.p1PunchHit += 1;
                  }
                  else
                  {
                     _root.p2PunchHit += 1;
                  }
               }
               enemy.cTimer = 20;
               enemy.life -= 1 + random(10);
            }
         }
      }
      if(Key.isDown(leftKey) and target.ai == false || target.leftKey == true and target.ai == true)
      {
         target._xscale = - target.scaleW;
         target.xspeed -= 0.5;
         if(target.ani._currentframe < 15)
         {
            if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
            {
               target.ani.gotoAndPlay("running");
            }
         }
         if(target.leftTimer > 0 and target.leftTimer < 3)
         {
            if(space.hitTest((target._x - target.dash) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true) and target.kiLevel > 3)
            {
               if(!space.hitTest((target._x - target.dash / 2) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
               {
                  if(target == player1 and _root.demoMode != true)
                  {
                     _root.ghostWalker = true;
                  }
               }
               teleport(target,- target.dash);
            }
         }
         target.leftTimer = 3;
      }
      else
      {
         target.leftTimer -= 1;
      }
      if(Key.isDown(rightKey) and target.ai == false || target.rightKey == true and target.ai == true)
      {
         target._xscale = target.scaleW;
         target.xspeed += 0.5;
         if(target.ani._currentframe < 15)
         {
            if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5 + target.yspeed)) * _root.scaleVar + yOff,true))
            {
               target.ani.gotoAndPlay("running");
            }
         }
         if(target.rightTimer > 0 and target.rightTimer < 3)
         {
            if(space.hitTest((target._x + target.dash) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true) and target.kiLevel > 3)
            {
               teleport(target,target.dash);
            }
         }
         target.rightTimer = 3;
      }
      else
      {
         target.rightTimer -= 1;
      }
      if(Key.isDown(upKey) and target.ai == false || target.upKey == true and target.ai == true)
      {
         if(space.hitTest(target._x * _root.scaleVar + xOff,(target._y + (target._height / 2 + 5)) * _root.scaleVar + yOff,true))
         {
            if(target.fly == true)
            {
               target.jumpPower = 15;
               target.fly = false;
               if(target == player1 and _root.demoMode != true)
               {
                  _root.usedDoubleJump = true;
               }
            }
         }
         else
         {
            if(target.jumpPower == 0)
            {
               target.ani.gotoAndPlay("pJump");
            }
            if(target.jumpPower < 14)
            {
               target.jumpPower += 2;
               if(target.jumpPower == 14)
               {
                  makeCharge(target);
               }
            }
         }
      }
      else
      {
         if(target.jumpPower != 0)
         {
            target.ani.gotoAndPlay("jump");
            target.yspeed -= 9 + target.jumpPower;
            if(target.jumpPower == 14)
            {
               target.fly = true;
            }
            if(target.jumpPower == 15)
            {
               target.flying = true;
               makeHole(target._x,target._y,true);
            }
         }
         target.jumpPower = 0;
      }
   }
}
function calcOffset()
{
   xOff = _X;
   yOff = _Y;
}
function manageTips()
{
   if(p1MessageTimer > 0)
   {
      p1MessageTimer -= 1;
   }
   else
   {
      p1MessageTimer = 0;
   }
   if(p2MessageTimer > 0)
   {
      p2MessageTimer -= 1;
   }
   else
   {
      p2MessageTimer = 0;
   }
   if(_root.dist < 300 and player1.life > 50 and player2.life == 100 and p1MessageTimer == 0)
   {
      makeMessageBox(player1._x,player1._y,"TO SHOOT ATTAK",6,player1);
      p1MessageTimer = 50;
   }
   if(_root.dist < 300 and player1.life != 100 and player1.kiLevel == player1.kiMax and p1MessageTimer == 0)
   {
      makeMessageBox(player1._x,player1._y,"TO USE SPECIAL",7,player1);
      p1MessageTimer = 50;
   }
   if(player1.concious == false and p1MessageTimer == 0)
   {
      makeMessageBox(player1._x,player1._y,"PUNCH AND KICK",5,player1);
      p1MessageTimer = 50;
   }
   if(player1.jumpPower == 14 and p1MessageTimer == 0)
   {
      makeMessageBox(player1._x,player1._y,"DOUBLE JUMP",1,player1);
      p1MessageTimer = 50;
   }
   if(player1.kiLevel < 1 and p1MessageTimer == 0)
   {
      makeMessageBox(player1._x,player1._y,"CHARGE UP ATTAK",2,player1);
      p1MessageTimer = 50;
   }
   if(player2.kiLevel < 1 and p2MessageTimer == 0 and _root.gameMode != "single")
   {
      makeMessageBox(player2._x,player2._y,"CHARGE UP ATTAK",2,player2);
      p2MessageTimer = 50;
   }
}
function initAi(target)
{
   target.ai = true;
   target.leftKey = false;
   target.rightKey = false;
   target.upKey = false;
   target.downKey = false;
   target.punchKey = false;
   target.throwKey = false;
   target.shootKey = false;
   if(target == player1)
   {
      target.enemy = player2;
   }
   else
   {
      target.enemy = player1;
   }
   if(_root.difficulty == 1)
   {
      target.reactionTime = 7;
   }
   else if(_root.difficulty == 2)
   {
      target.reactionTime = 5;
   }
   else
   {
      target.reactionTime = 3;
   }
   target.reactionTimer = 0;
   target.targetX = 0;
   target.targetY = 0;
   target.state = "attack";
   target.stateTimer = 50;
   target.judgeTimer = 0;
   target.bottled = false;
   target.useSpecial = 20;
   target.savingKi = true;
}
function aiControl(target)
{
   if(_root.game.bottleNeck == true)
   {
      if(target._y < _root.game.bottleNeckY and target.enemy._y > _root.game.bottleNeckY)
      {
         target.bottled = true;
         target.targetX = _root.game.bottleNeckX1;
         target.targetY = _root.game.bottleNeckY1;
      }
      else if(target._y > _root.game.bottleNeckY and target.enemy._y < _root.game.bottleNeckY)
      {
         target.bottled = true;
         target.targetX = _root.game.bottleNeckX2;
         target.targetY = _root.game.bottleNeckY2;
      }
      else
      {
         target.bottled = false;
      }
   }
   var _loc7_ = random(400);
   if(_loc7_ == true)
   {
      if(target.savingKi == true)
      {
         target.savingKi = false;
      }
      else
      {
         target.savingKi = true;
      }
   }
   if(target.bottled == false)
   {
      if(target.judgeTimer > 0)
      {
         target.judgeTimer -= 1;
      }
      else if(target.state == "attack" || target.state == "defend")
      {
         target.targetX = target.enemy._x;
         target.targetY = target.enemy._y;
      }
      else if(target.state == "retreat")
      {
         target.targetX = target.enemy._x + 100;
         target.targetY = target.enemy._y - 100;
      }
   }
   if(target.stateTimer > 0)
   {
      target.stateTimer -= 1;
   }
   else
   {
      changeState = random(4);
      if(changeState == 1)
      {
      }
      if(changeState == 2)
      {
         target.state = "attack";
         target.stateTimer = random(100);
      }
      if(changeState == 3)
      {
         target.state = "defend";
         target.stateTimer = random(40);
      }
   }
   if(target.ai == false)
   {
      initAi(target);
   }
   var _loc5_ = target._x - target.targetX;
   var _loc4_ = target._y - target.targetY;
   var _loc3_ = Math.sqrt(_loc4_ * _loc4_ + _loc5_ * _loc5_);
   var _loc8_;
   if(target.savingKi == false)
   {
      if(_loc3_ < 600 and _loc3_ > 60 and target.kiLevel > 5)
      {
         _loc8_ = random(10);
         if(_loc8_ == 3)
         {
            if(space.hitTest((target._x + target._xscale * 2) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
            {
               target.shootKey = true;
            }
         }
      }
      else
      {
         target.shootKey = false;
      }
   }
   else
   {
      target.shootKey = false;
   }
   if(_loc3_ < 600 and _loc3_ > 140 and target.kiLevel >= target.kiMax)
   {
      _loc8_ = random(target.useSpecial);
      if(_loc8_ == 3)
      {
         if(space.hitTest((target._x + target._xscale * 2) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
         {
            target.throwKey = true;
         }
      }
   }
   else
   {
      target.throwKey = false;
   }
   var _loc6_;
   if(_loc3_ < 30 || target.objAttached != false and _loc3_ > 50 and _loc3_ < 500)
   {
      if(_root.difficulty == 1)
      {
         _loc6_ = random(7);
      }
      else if(_root.difficulty == 2)
      {
         _loc6_ = random(5);
      }
      else
      {
         _loc6_ = random(3);
      }
      if(_loc6_ == 1)
      {
         target.punchKey = true;
      }
   }
   else
   {
      target.punchKey = false;
   }
   if(_loc4_ < 100)
   {
      target.jumpAim = 10;
   }
   else
   {
      target.jumpAim = 14;
   }
   if(_loc3_ - _loc4_ > 20)
   {
      if(space.hitTest((target._x - 30) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         if(target.targetX < target._x and target.jumpPower > 5)
         {
            teleport(target,- target.dash);
            target.jumpPower = 0;
            target.upKey = false;
         }
      }
      else if(target.targetX < target._x)
      {
         if(_loc4_ < 100)
         {
            if(!space.hitTest((target._x - 30) * _root.scaleVar + xOff,(target._y - 100) * _root.scaleVar + yOff,true))
            {
               target.jumpAim = 14;
            }
         }
         if(target.jumpPower < target.jumpAim)
         {
            target.upKey = true;
         }
         else
         {
            target.upKey = false;
         }
      }
      if(space.hitTest((target._x + 30) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         if(target.targetX > target._x and target.jumpPower > 5)
         {
            teleport(target,target.dash);
            target.jumpPower = 0;
            target.upKey = false;
         }
      }
      else if(target.targetX > target._x)
      {
         if(_loc4_ < 100)
         {
            if(!space.hitTest((target._x + 30) * _root.scaleVar + xOff,(target._y - 100) * _root.scaleVar + yOff,true))
            {
               target.jumpAim = 14;
            }
         }
         if(target.jumpPower < target.jumpAim)
         {
            target.upKey = true;
         }
         else
         {
            target.upKey = false;
         }
      }
   }
   if(target.yspeed < -4)
   {
      if(space.hitTest((target._x - 20) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         if(!space.hitTest((target._x + 20) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
         {
            target.xspeed -= 4;
         }
      }
      else if(space.hitTest((target._x + 20) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         target.xspeed += 4;
      }
   }
   if(target.state == "attack")
   {
      if(_loc3_ - _loc4_ < 20 and _loc3_ > 50 and _loc4_ > 0)
      {
         if(target.jumpPower < target.jumpAim)
         {
            target.upKey = true;
         }
         else
         {
            target.upKey = false;
         }
      }
      else if(_loc3_ > 50 and _loc4_ < 0 and _loc3_ + _loc4_ < 20)
      {
         if(!space.hitTest(target._x * _root.scaleVar + xOff,(target._y + target._height / 2 + 5) * _root.scaleVar + yOff,true))
         {
            target.shootKey = true;
         }
      }
   }
   else if(_loc3_ - _loc4_ < 20 and _loc3_ > 50 and _loc4_ > 0 || _loc3_ > 50 and _loc4_ < 0 and _loc3_ + _loc4_ < 20)
   {
      if(space.hitTest((target._x + 30) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         target.targetX = target._x + 30;
      }
      if(space.hitTest((target._x - 30) * _root.scaleVar + xOff,target._y * _root.scaleVar + yOff,true))
      {
         target.targetX = target._x - 30;
      }
      if(target.judgeTimer == 0)
      {
         target.judgeTimer = 20;
      }
   }
   if(target.targetX > target._x)
   {
      if(target.leftKey == true)
      {
         target.reactionTimer = 0;
      }
      else
      {
         target.reactionTimer += 1;
      }
      target.leftKey = false;
      if(target.reactionTimer >= target.reactionTime)
      {
         target.rightKey = true;
      }
   }
   else
   {
      if(target.rightKey == true)
      {
         target.reactionTimer = 0;
      }
      else
      {
         target.reactionTimer += 1;
      }
      target.rightKey = false;
      if(target.reactionTimer >= target.reactionTime)
      {
         target.leftKey = true;
      }
   }
   if(target.kiLevel < target.kiMax / 2)
   {
      target.kiDownTimer += 1;
   }
   else if(target.kiLevel == target.kiMax)
   {
      target.kiDownTimer = 0;
   }
   if(_loc3_ > 200 and target.kiDownTimer > 60)
   {
      if(space.hitTest(target._x * _root.scaleVar + xOff,(target._y + target._height / 2 + 5) * _root.scaleVar + yOff,true))
      {
         target.downKey = false;
      }
      else
      {
         target.downKey = true;
      }
   }
   else
   {
      target.downKey = false;
   }
}
function startGame()
{
   init(player1);
   init(player2);
}
_root.holeId = 0;
roof = -1000;
grav = 0.6;
_root.p1Punch = 0;
_root.p2Punch = 0;
_root.p1PunchHit = 0;
_root.p2PunchHit = 0;
_root.p1Ki = 0;
_root.p2Ki = 0;
_root.p1KiHit = 0;
_root.p2KiHit = 0;
_root.p1Specials = 0;
_root.p2Specials = 0;
if(_root.p1dress == undefined)
{
   player1.dress = 6;
   player2.dress = 4;
}
else
{
   player1.dress = _root.p1dress;
   player2.dress = _root.p2dress;
}
var breakX = 12;
var breakY = 12;
if(_root.notifications == true)
{
   makeMessageBox(box._x,box._y,"TO PICK UP",2,box);
}
d;
player1._xscale = - player1._xscale;
onEnterFrame = function()
{
   calcOffset();
   if(_root.paused != storedPaused)
   {
      player1.ani.play();
      player2.ani.play();
      storedPaused = _root.paused;
   }
   if(_root.paused == false)
   {
      if(player1.life > 0)
      {
         if(_root.demoMode == true)
         {
            if(_root.hud.fader._currentframe > 30)
            {
               _root.gotoAndStop("mainMenu");
            }
            if(Key.isDown(32))
            {
               _root.gotoAndStop("mainMenu");
            }
            aiControl(player1);
         }
         playerControls(player1,player2,_root.p1UpKey,_root.p1LeftKey,_root.p1RightKey,_root.p1ShootKey,_root.p1PunchKey,_root.p1ThrowKey,_root.p1DownKey);
      }
      if(player1.life > 0)
      {
         if(_root.gameMode == "single")
         {
            aiControl(player2);
         }
         playerControls(player2,player1,_root.p2UpKey,_root.p2LeftKey,_root.p2RightKey,_root.p2ShootKey,_root.p2PunchKey,_root.p2ThrowKey,_root.p2DownKey);
      }
      moveObj(player1);
      moveObj(player2);
   }
   else
   {
      player1.ani.stop();
      player2.ani.stop();
   }
   _root.p1Life = Math.round(player1.life);
   _root.p2Life = Math.round(player2.life);
   if(_root.notifications == true and _root.demoMode == false)
   {
      manageTips();
   }
   effects.p1Arrow._x = player1._x;
   effects.p1Arrow._y = player1._y;
   effects.p2Arrow._x = player2._x;
   effects.p2Arrow._y = player2._y;
};
gotoAndStop(_root.selectedLevel);
