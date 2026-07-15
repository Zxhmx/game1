on(release){
   if(_root.unlockedLevel >= 2)
   {
      if(_root.currentPlayer == 1)
      {
         _root.p1dress = 7;
      }
      else
      {
         _root.p2dress = 7;
      }
      _root.currentPlayer += 1;
   }
}
