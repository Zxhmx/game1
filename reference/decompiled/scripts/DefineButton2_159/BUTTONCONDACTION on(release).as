on(release){
   if(_root.unlockedLevel >= 3)
   {
      if(_root.currentPlayer == 1)
      {
         _root.p1dress = 8;
      }
      else
      {
         _root.p2dress = 8;
      }
      _root.currentPlayer += 1;
   }
}
