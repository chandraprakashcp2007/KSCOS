import 'package:flutter/material.dart';
import 'dart:ui';

import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'home_screen.dart';



class LoginScreen extends StatefulWidget {

  const LoginScreen({super.key});


  @override
  State<LoginScreen> createState() => _LoginScreenState();

}




class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {


  final emailController = TextEditingController();
  final passwordController = TextEditingController();


  bool hidePassword = true;
  bool loading = false;


  late AnimationController animationController;
  late Animation<double> fadeAnimation;
  late Animation<double> scaleAnimation;



  @override
  void initState(){

    super.initState();


    animationController = AnimationController(

      duration: const Duration(seconds:2),

      vsync:this,

    );



    fadeAnimation = Tween<double>(

      begin:0,

      end:1,

    ).animate(

      CurvedAnimation(

        parent:animationController,

        curve:Curves.easeIn,

      ),

    );



    scaleAnimation = Tween<double>(

      begin:0.8,

      end:1,

    ).animate(

      CurvedAnimation(

        parent:animationController,

        curve:Curves.easeOutBack,

      ),

    );



    animationController.forward();

  }




  @override
  void dispose(){

    animationController.dispose();

    emailController.dispose();

    passwordController.dispose();

    super.dispose();

  }





  void login(){


    String email =
    emailController.text.trim();



    if(email.isEmpty){

      message("Enter KIOT Email ID");

      return;

    }



    if(!email.endsWith("@kiot.ac.in")){

      message("Use only KIOT Email ID");

      return;

    }



    if(passwordController.text.isEmpty){

      message("Enter Password");

      return;

    }



    setState(() {

      loading=true;

    });




    Future.delayed(

      const Duration(seconds:2),

          (){


        setState(() {

          loading=false;

        });



        Navigator.pushReplacement(

          context,

          MaterialPageRoute(

              builder:(context)=>

              const HomeScreen()

          ),

        );


      },

    );


  }






  void message(String text){

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content:Text(text),

        behavior:SnackBarBehavior.floating,

      ),

    );

  }






  @override
  Widget build(BuildContext context){


    return Scaffold(


      body:Container(


        width:double.infinity,

        height:double.infinity,



        decoration:const BoxDecoration(


          gradient:LinearGradient(


            begin:Alignment.topLeft,

            end:Alignment.bottomRight,


            colors:[


              Color(0xff020024),

              Color(0xff0F2027),

              Color(0xff203A43),


            ],

          ),

        ),




        child:SafeArea(


          child:Center(


            child:SingleChildScrollView(


              padding:
              const EdgeInsets.all(25),



              child:FadeTransition(


                opacity:fadeAnimation,


                child:ScaleTransition(


                  scale:scaleAnimation,


                  child:Column(


                    children:[



                      Container(


                        padding:
                        const EdgeInsets.all(22),


                        decoration:BoxDecoration(


                          color:
                          Colors.white.withOpacity(0.15),


                          borderRadius:
                          BorderRadius.circular(35),


                        ),



                        child:Image.asset(


                          "assets/images/kscos_logo.png",


                          width:130,


                        ),


                      ),





                      const SizedBox(height:25),





                      const Text(


                        "Welcome Back 👋",


                        style:TextStyle(


                          color:Colors.white,

                          fontSize:34,

                          fontWeight:FontWeight.bold,

                        ),


                      ),




                      const SizedBox(height:10),





                      const Text(


                        "KIOT Smart Campus\nOrdering System",


                        textAlign:TextAlign.center,


                        style:TextStyle(


                          color:Colors.white70,

                          fontSize:16,


                        ),


                      ),





                      const SizedBox(height:35),





                      ClipRRect(


                        borderRadius:
                        BorderRadius.circular(35),


                        child:BackdropFilter(


                          filter:ImageFilter.blur(

                            sigmaX:15,

                            sigmaY:15,

                          ),



                          child:Container(


                            padding:
                            const EdgeInsets.all(25),


                            decoration:BoxDecoration(


                              color:
                              Colors.white.withOpacity(0.12),


                              borderRadius:
                              BorderRadius.circular(35),


                              border:Border.all(

                                color:
                                Colors.white24,

                              ),


                            ),



                            child:Column(


                              children:[



                                inputField(

                                  emailController,

                                  "KIOT Email ID",

                                  Icons.school,

                                  hint:
                                  "Example: 2k25ecx04@kiot.ac.in",

                                ),




                                const SizedBox(height:20),




                                inputField(

                                  passwordController,

                                  "Password",

                                  Icons.lock_outline,

                                  password:true,

                                  hint:
                                  "Enter your password",

                                ),





                                Align(


                                  alignment:
                                  Alignment.centerRight,


                                  child:TextButton(


                                    onPressed:(){


                                      Navigator.push(

                                        context,

                                        MaterialPageRoute(

                                          builder:(context)=>

                                          const ForgotPasswordScreen(),

                                        ),

                                      );


                                    },


                                    child:
                                    const Text(

                                      "Forgot Password?",

                                      style:TextStyle(

                                        color:
                                        Colors.white70,

                                      ),

                                    ),

                                  ),

                                ),






                                const SizedBox(height:10),





                                SizedBox(


                                  width:
                                  double.infinity,


                                  height:55,



                                  child:ElevatedButton(



                                    onPressed:login,



                                    style:
                                    ElevatedButton.styleFrom(



                                      backgroundColor:
                                      Colors.greenAccent,


                                      shape:
                                      RoundedRectangleBorder(


                                        borderRadius:
                                        BorderRadius.circular(20),


                                      ),

                                    ),





                                    child:

                                    loading

                                        ?

                                    const CircularProgressIndicator(

                                      color:Colors.black,

                                    )

                                        :

                                    const Text(

                                      "LOGIN",

                                      style:TextStyle(

                                        color:Colors.black,

                                        fontSize:18,

                                        fontWeight:
                                        FontWeight.bold,

                                      ),

                                    ),



                                  ),

                                ),



                              ],


                            ),


                          ),


                        ),


                      ),






                      const SizedBox(height:20),





                      TextButton(


                        onPressed:(){


                          Navigator.push(

                            context,

                            MaterialPageRoute(

                              builder:(context)=>

                              const RegisterScreen(),

                            ),

                          );


                        },


                        child:
                        const Text(


                          "Don't have an account? Register",


                          style:TextStyle(

                            color:Colors.white,

                          ),


                        ),


                      )



                    ],


                  ),


                ),


              ),


            ),


          ),


        ),


      ),


    );


  }







  Widget inputField(

      TextEditingController controller,

      String title,

      IconData icon,

      {

        bool password=false,

        String? hint,

      }

      ){



    return TextField(


      controller:controller,


      obscureText:
      password && hidePassword,



      style:
      const TextStyle(

        color:Colors.white,

      ),




      decoration:InputDecoration(


        labelText:title,


        hintText:hint,



        hintStyle:
        const TextStyle(

          color:Colors.white54,

          fontSize:13,

        ),



        labelStyle:
        const TextStyle(

          color:Colors.white,

        ),




        prefixIcon:
        Icon(

          icon,

          color:Colors.white,

        ),




        suffixIcon:

        password

            ?

        IconButton(

          icon:Icon(

            hidePassword

                ? Icons.visibility_off

                : Icons.visibility,

            color:Colors.white,

          ),



          onPressed:(){

            setState(() {

              hidePassword =
              !hidePassword;

            });


          },

        )

            :

        null,





        filled:true,


        fillColor:
        Colors.white.withOpacity(0.10),





        enabledBorder:
        OutlineInputBorder(


          borderRadius:
          BorderRadius.circular(20),


          borderSide:
          const BorderSide(

            color:Colors.white38,

          ),


        ),





        focusedBorder:
        OutlineInputBorder(


          borderRadius:
          BorderRadius.circular(20),


          borderSide:
          const BorderSide(

            color:Colors.white,

            width:2,

          ),


        ),



      ),


    );


  }


}