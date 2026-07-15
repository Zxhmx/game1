onClipEvent(enterFrame){
   if(_name != "trail")
   {
      life -= 1;
      if(life == 49)
      {
         _alpha = 100;
      }
      else if(life < 10)
      {
         _alpha = _alpha - 10;
      }
      if(_alpha == 0)
      {
         removeMovieClip(this);
      }
      if(_root.paused == false)
      {
         play();
      }
      else
      {
         stop();
      }
   }
}
