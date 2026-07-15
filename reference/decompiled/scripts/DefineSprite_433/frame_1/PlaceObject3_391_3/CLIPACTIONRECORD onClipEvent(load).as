onClipEvent(load){
   if(_name != "smokeHole")
   {
      _alpha = 100;
      _rotation = random(360);
   }
   else
   {
      stop();
      _alpha = 0;
   }
}
