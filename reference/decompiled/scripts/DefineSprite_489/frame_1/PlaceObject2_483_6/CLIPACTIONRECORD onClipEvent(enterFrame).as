onClipEvent(enterFrame){
   targetX = startX + _width * (1 - Math.round(_root.game.player2.life) / 100);
   _X = _X - (_X - targetX) / 5;
}
