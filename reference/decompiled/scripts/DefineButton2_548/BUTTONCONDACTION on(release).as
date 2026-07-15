on(release){
   fade.play();
   if(tournament != true)
   {
      fade.target = "mainMenu";
   }
   else
   {
      fade.target = "tournamentScreen";
   }
}
