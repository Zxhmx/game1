onClipEvent(enterFrame){
   var player1 = _root.game.player2;
   if(player1.superSpeed == true)
   {
      if(_alpha < 30)
      {
         _alpha = _alpha + 10;
      }
   }
   else if(_alpha > 0)
   {
      _alpha = _alpha - 10;
   }
   _X = player1._x + player1.xspeed;
   _Y = player1._y + player1.yspeed;
   var adjside = player1._x - (player1._x + player1.xspeed);
   var oppside = -1 * (player1._y - (player1._y + player1.yspeed));
   var dist = Math.sqrt(opp * opp + adj * adj);
   var angle = Math.atan2(oppside,adjside);
   angle = angle / 3.141592653589793 * 180;
   _rotation = -1 * angle - 180;
}
