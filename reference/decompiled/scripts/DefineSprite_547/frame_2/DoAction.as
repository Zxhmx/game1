timer = 0;
onEnterFrame = function()
{
   timer += 1;
   if(timer == 20)
   {
      _root.score = finalScore;
      _root.sendScore();
   }
};
