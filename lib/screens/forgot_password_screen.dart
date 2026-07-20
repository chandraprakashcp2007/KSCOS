import 'package:flutter/material.dart';


class ForgotPasswordScreen extends StatefulWidget {

  const ForgotPasswordScreen({super.key});


  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();

}



class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {


  final emailController = TextEditingController();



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

              Color(0xff020024),

              Color(0xff0F2027),

              Color(0xff203A43),

            ],

          ),

        ),




        child: SafeArea(


          child: Center(


            child: SingleChildScrollView(


              padding: const EdgeInsets.all(25),



              child: Column(


                children: [



                  // Back button

                  Align(

                    alignment: Alignment.topLeft,


                    child: IconButton(


                      onPressed: () {

                        Navigator.pop(context);

                      },


                      icon: const Icon(

                        Icons.arrow_back,

                        color: Colors.white,

                      ),


                    ),

                  ),





                  const SizedBox(height: 30),






                  // Lock Icon


                  Container(


                    padding: const EdgeInsets.all(25),


                    decoration: BoxDecoration(


                      color: Colors.white.withOpacity(0.15),


                      shape: BoxShape.circle,


                    ),




                    child: const Icon(


                      Icons.lock_reset,

                      size: 80,


                      color: Colors.white,


                    ),



                  ),






                  const SizedBox(height: 35),





                  const Text(


                    "Forgot Password?",


                    style: TextStyle(


                      color: Colors.white,


                      fontSize: 34,


                      fontWeight: FontWeight.bold,


                    ),


                  ),





                  const SizedBox(height: 12),





                  const Text(


                    "Enter your KIOT email address\nand we will send you a reset link",


                    textAlign: TextAlign.center,


                    style: TextStyle(


                      color: Colors.white70,


                      fontSize: 16,


                    ),


                  ),






                  const SizedBox(height: 45),







                  // Card


                  Container(


                    padding: const EdgeInsets.all(25),



                    decoration: BoxDecoration(


                      color: Colors.white,


                      borderRadius: BorderRadius.circular(30),



                      boxShadow: [


                        BoxShadow(

                          color:

                          Colors.black.withOpacity(0.25),

                          blurRadius: 20,

                        )

                      ],


                    ),





                    child: Column(


                      children: [





                        TextField(


                          controller: emailController,



                          keyboardType:

                          TextInputType.emailAddress,



                          decoration: InputDecoration(


                            labelText: "KIOT Email",


                            hintText:

                            "example@kiot.ac.in",



                            prefixIcon:

                            const Icon(

                              Icons.email,

                            ),



                            border:

                            OutlineInputBorder(


                              borderRadius:

                              BorderRadius.circular(18),


                            ),


                          ),



                        ),





                        const SizedBox(height: 30),





                        SizedBox(


                          width: double.infinity,


                          height: 55,



                          child: ElevatedButton(



                            onPressed: () {


                              // Firebase password reset later



                              ScaffoldMessenger.of(context)

                                  .showSnackBar(


                                const SnackBar(

                                  content: Text(

                                    "Reset link will be sent to your email",

                                  ),

                                ),


                              );


                            },




                            style:

                            ElevatedButton.styleFrom(



                              backgroundColor:

                              const Color(0xff0F2027),



                              shape:

                              RoundedRectangleBorder(



                                borderRadius:

                                BorderRadius.circular(18),


                              ),


                            ),





                            child: const Text(


                              "SEND RESET LINK",



                              style: TextStyle(


                                color: Colors.white,


                                fontSize: 16,


                                fontWeight:

                                FontWeight.bold,


                              ),


                            ),



                          ),



                        ),





                      ],


                    ),


                  ),





                  const SizedBox(height: 25),






                  TextButton(


                    onPressed: () {


                      Navigator.pop(context);


                    },



                    child: const Text(


                      "Back to Login",



                      style: TextStyle(


                        color: Colors.white,


                        fontSize: 16,


                      ),


                    ),



                  )




                ],


              ),


            ),


          ),


        ),


      ),


    );

  }

}