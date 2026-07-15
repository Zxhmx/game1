onClipEvent(load){
   var target;
   var speedf = (_X - target._x) / 20;
   xspeed += - speedf;
   var speedf = (_Y - target._y) / 20;
   yspeed += - speedf;
   yspeed -= 2;
   speed = 0.8;
   maxSpeed = 20;
   owner.xspeed *= 0.5;
   owner.yspeed *= 0.5;
   life = 100;
   if(_name == "kiBallc")
   {
      stop();
      _alpha = 0;
   }
   else
   {
      _alpha = 100;
   }
}
