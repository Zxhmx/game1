function motionBlur(target, decay, checkCol)
{
   var _loc4_;
   var _loc2_;
   var _loc5_;
   if(_root.highGraphics == true and dontDoItNow == true)
   {
      _loc4_ = new flash.filters.BlurFilter(0,0,3);
      _loc2_ = 0;
      if(target.xspeed - camXspeed > 0)
      {
         _loc2_ += target.xspeed - camXspeed;
      }
      else
      {
         _loc2_ -= target.xspeed - camXspeed;
      }
      _loc4_.blurX = _loc2_ * decay * scaleVar;
      _loc5_ = _loc2_;
      if(target.yspeed - camYspeed > 0)
      {
         _loc2_ += target.yspeed - camYspeed;
      }
      else
      {
         _loc2_ -= target.yspeed - camYspeed;
      }
      _loc4_.blurY = (_loc2_ - _loc5_) * decay * scaleVar;
      target.filters = [_loc4_];
   }
   else
   {
      target.filters = [null];
   }
}
function moveCam()
{
   focusX = 300 - (game.player1._x + (game.player2._x - game.player1._x) / 2) * scaleVar;
   focusY = 200 - (game.player1._y + (game.player2._y - game.player1._y) / 2) * scaleVar;
   camXspeed = _X - focusX;
   camYspeed = _Y - focusY;
   _X = _X - camXspeed;
   _Y = _Y - camYspeed;
   hud._x = - _root._x + hud.size._width / 2;
   hud._y = - _root._y + hud.size._height / 2;
}
function scaler()
{
   var _loc2_ = game.player1._x - game.player2._x;
   var _loc1_ = game.player1._y - game.player2._y;
   dist = Math.sqrt(_loc1_ * _loc1_ + _loc2_ * _loc2_);
   if(dist > 350)
   {
      scale = 100 - (dist - 350) / (dist / 100);
   }
   else
   {
      scale = 100;
   }
   game._xscale = scale;
   game._yscale = scale;
   scaleVar = game._xscale / 100;
}
stop();
scaleVar = 1;
winner = false;
dist = 1000;
onEnterFrame = function()
{
   watchMedals();
   if(game.player2.life != undefined)
   {
      if(game.player2.life <= 0)
      {
         winner = "player1";
      }
      else if(game.player1.life <= 0)
      {
         winner = "player2";
      }
   }
   if(winner != false)
   {
      hud.fader.play();
   }
   scaler();
   moveCam();
};
