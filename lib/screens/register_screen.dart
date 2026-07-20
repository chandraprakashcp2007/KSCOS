import 'package:flutter/material.dart';
import 'dart:ui';


class RegisterScreen extends StatefulWidget {

  const RegisterScreen({super.key});


  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();

}




class _RegisterScreenState extends State<RegisterScreen> {



  final nameController = TextEditingController();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  final confirmPasswordController = TextEditingController();



  bool hidePassword = true;

  bool hideConfirmPassword = true;





  @override
  void dispose(){

    nameController.dispose();

    emailController.dispose();

    passwordController.dispose();

    confirmPasswordController.dispose();

    super.dispose();

  }






  void createAccount(){


    if(nameController.text.isEmpty){

      message("Enter your name");

      return;

    }



    if(!emailController.text
        .contains("@kiot.ac.in")){


      message("Enter valid KIOT Email");

      return;

    }




    if(passwordController.text.length < 6){


      message("Password minimum 6 characters");


      return;

    }





    if(passwordController.text !=
        confirmPasswordController.text){


      message("Password not matching");


      return;

    }



    message("Account Created Successfully 🚀");


  }







  void message(String text){


    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content:Text(text),

        behavior:
        SnackBarBehavior.floating,

      ),

    );


  }






  @override
  Widget build(BuildContext context) {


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



          child:SingleChildScrollView(



            padding:
            const EdgeInsets.all(25),




            child:Column(



              children:[





                Align(


                  alignment:
                  Alignment.topLeft,


                  child:IconButton(



                    onPressed:(){


                      Navigator.pop(context);


                    },


                    icon:
                    const Icon(


                      Icons.arrow_back,

                      color:Colors.white,


                    ),



                  ),



                ),





                const SizedBox(height:10),






                Container(



                  padding:
                  const EdgeInsets.all(20),



                  decoration:BoxDecoration(



                    color:
                    Colors.white.withOpacity(0.15),



                    borderRadius:
                    BorderRadius.circular(35),



                  ),





                  child:Image.asset(



                    "assets/images/kscos_logo.png",



                    width:110,



                  ),



                ),





                const SizedBox(height:25),






                const Text(



                  "Create Account 🚀",



                  style:TextStyle(



                    color:Colors.white,

                    fontSize:32,

                    fontWeight:
                    FontWeight.bold,



                  ),



                ),





                const SizedBox(height:10),






                const Text(



                  "Join KIOT Smart Campus\nOrdering System",



                  textAlign:
                  TextAlign.center,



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



                    filter:
                    ImageFilter.blur(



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






                          customField(



                            nameController,

                            "Full Name",

                            Icons.person,

                            example:
                            "Enter your full name",



                          ),






                          const SizedBox(height:18),







                          customField(



                            emailController,

                            "KIOT Email ID",

                            Icons.school,

                            example:
                            "Example: 2k25ecx04@kiot.ac.in",



                          ),






                          const SizedBox(height:18),







                          customField(



                            passwordController,

                            "Password",

                            Icons.lock_outline,

                            password:true,

                            example:
                            "Create password",



                          ),






                          const SizedBox(height:18),







                          customField(



                            confirmPasswordController,

                            "Confirm Password",

                            Icons.lock_reset,

                            password:true,

                            confirm:true,

                            example:
                            "Re-enter password",



                          ),








                          const SizedBox(height:30),






                          SizedBox(



                            width:
                            double.infinity,



                            height:55,





                            child:
                            ElevatedButton(



                              onPressed:createAccount,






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
                              const Text(



                                "CREATE ACCOUNT",




                                style:TextStyle(



                                  color:
                                  Colors.black,

                                  fontSize:17,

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



                    Navigator.pop(context);



                  },



                  child:
                  const Text(



                    "Already have an account? Login",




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



    );


  }








  Widget customField(



      TextEditingController controller,

      String title,

      IconData icon,

      {

        bool password=false,

        bool confirm=false,

        String? example,

      }



      ){



    return TextField(



      controller:controller,



      obscureText:

      password &&

          (confirm
              ? hideConfirmPassword
              : hidePassword),






      style:
      const TextStyle(



        color:Colors.white,

        fontSize:16,



      ),







      decoration:
      InputDecoration(





        labelText:title,




        hintText:example,





        labelStyle:
        const TextStyle(



          color:Colors.white,



        ),






        hintStyle:
        const TextStyle(



          color:Colors.white54,

          fontSize:13,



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



          icon:
          Icon(



            (confirm
                ? hideConfirmPassword
                : hidePassword)



                ?

            Icons.visibility_off

                :

            Icons.visibility,



            color:Colors.white,



          ),





          onPressed:(){



            setState(() {



              if(confirm){



                hideConfirmPassword =
                !hideConfirmPassword;



              }

              else{



                hidePassword =
                !hidePassword;



              }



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