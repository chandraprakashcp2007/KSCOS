import 'package:flutter/material.dart';
import 'dart:async';

import 'login_screen.dart';


class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});


  @override
  State<SplashScreen> createState() => _SplashScreenState();

}



class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {


  late AnimationController controller;

  late Animation<double> scaleAnimation;

  late Animation<double> fadeAnimation;



  @override
  void initState() {

    super.initState();



    controller = AnimationController(

      duration: const Duration(seconds: 2),

      vsync: this,

    );



    scaleAnimation = Tween<double>(

      begin: 0.5,

      end: 1.0,

    ).animate(

      CurvedAnimation(

        parent: controller,

        curve: Curves.easeOutBack,

      ),

    );



    fadeAnimation = Tween<double>(

      begin: 0,

      end: 1,

    ).animate(

      CurvedAnimation(

        parent: controller,

        curve: Curves.easeIn,

      ),

    );



    controller.forward();



    // Navigate to Login after 5 seconds

    Timer(

      const Duration(seconds: 5),

          () {


        if (!mounted) return;



        Navigator.pushReplacement(

          context,


          PageRouteBuilder(


            transitionDuration:

            const Duration(milliseconds: 800),



            pageBuilder:

                (context, animation, secondaryAnimation) {


              return const LoginScreen();


            },



            transitionsBuilder:

                (context, animation, secondaryAnimation, child) {



              return FadeTransition(

                opacity: animation,

                child: child,

              );


            },


          ),


        );


      },


    );


  }





  @override
  void dispose() {

    controller.dispose();

    super.dispose();

  }





  @override
  Widget build(BuildContext context) {


    return Scaffold(


      body: Container(


        width: double.infinity,

        height: double.infinity,



        decoration: const BoxDecoration(



          gradient: LinearGradient(


            begin: Alignment.topLeft,

            end: Alignment.bottomRight,



            colors: [


              Color(0xff0F2027),

              Color(0xff203A43),

              Color(0xff2C5364),


            ],


          ),


        ),




        child: Center(



          child: Column(



            mainAxisAlignment:

            MainAxisAlignment.center,



            children: [



              ScaleTransition(



                scale: scaleAnimation,



                child: FadeTransition(



                  opacity: fadeAnimation,



                  child: Container(



                    padding:

                    const EdgeInsets.all(25),




                    decoration: BoxDecoration(



                      color:

                      Colors.white.withOpacity(0.15),




                      borderRadius:

                      BorderRadius.circular(30),




                      boxShadow: [



                        BoxShadow(



                          color:

                          Colors.black.withOpacity(0.25),



                          blurRadius: 25,

                          spreadRadius: 5,


                        ),


                      ],


                    ),




                    child: Image.asset(



                      "assets/images/kscos_logo.png",



                      width: 170,



                    ),



                  ),



                ),



              ),





              const SizedBox(height:35),





              FadeTransition(



                opacity: fadeAnimation,



                child: const Text(



                  "KSCOS",



                  style: TextStyle(



                    color: Colors.white,

                    fontSize:42,

                    fontWeight:

                    FontWeight.bold,

                    letterSpacing:5,


                  ),



                ),



              ),





              const SizedBox(height:12),





              FadeTransition(



                opacity: fadeAnimation,



                child: const Text(



                  "KIOT Smart Campus\nOrdering System",




                  textAlign:

                  TextAlign.center,



                  style: TextStyle(



                    color:

                    Colors.white70,



                    fontSize:16,

                    letterSpacing:1,



                  ),



                ),



              ),





              const SizedBox(height:50),





              const LoadingDots(),





              const SizedBox(height:70),





              const Text(



                "Powered by Chandra Prakash",




                style: TextStyle(



                  color:

                  Colors.white54,



                  fontSize:13,



                ),



              ),



            ],



          ),



        ),



      ),



    );

  }


}







class LoadingDots extends StatefulWidget {


  const LoadingDots({super.key});



  @override

  State<LoadingDots> createState() => _LoadingDotsState();


}





class _LoadingDotsState extends State<LoadingDots>

    with SingleTickerProviderStateMixin {



  late AnimationController controller;





  @override

  void initState() {


    super.initState();



    controller = AnimationController(



      duration:

      const Duration(seconds:1),



      vsync:this,



    )..repeat();



  }






  @override

  Widget build(BuildContext context) {



    return AnimatedBuilder(



      animation:controller,



      builder:(context,child){



        return Row(



          mainAxisAlignment:

          MainAxisAlignment.center,



          children:

          List.generate(3,(index){



            double value =

                (controller.value +

                    index * 0.3) % 1;



            return Padding(



              padding:

              const EdgeInsets.symmetric(

                  horizontal:5),




              child:Opacity(



                opacity:

                value < 0.3

                    ? 0.3

                    : value,



                child:

                const CircleAvatar(



                  radius:5,

                  backgroundColor:

                  Colors.white,



                ),



              ),



            );



          }),



        );



      },



    );

  }





  @override

  void dispose(){


    controller.dispose();


    super.dispose();


  }



}