onClipEvent(enterFrame){
   if(_root.gameMode != "single")
   {
      gotoAndStop(_root.currentPlayer);
   }
}
