on(release){
   if(_root.unlockedLevel >= 1)
   {
      if(_root.currentPlayer == 1)
      {
         _root.p1dress = 4;
      }
      else
      {
         _root.p2dress = 4;
      }
      _root.currentPlayer += 1;
   }
}
