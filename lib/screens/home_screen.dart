import 'package:flutter/material.dart';


class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});


  @override
  State<HomeScreen> createState() => _HomeScreenState();

}



class _HomeScreenState extends State<HomeScreen> {


  int selectedIndex = 0;



  @override
  Widget build(BuildContext context) {


    return Scaffold(

      backgroundColor: const Color(0xffF5F7FB),



      body: SafeArea(


        child: SingleChildScrollView(


          child: Column(


            children: [



              // TOP HEADER

              Container(


                width: double.infinity,


                padding: const EdgeInsets.fromLTRB(20,25,20,30),



                decoration: const BoxDecoration(


                  gradient: LinearGradient(


                    colors: [

                      Color(0xff0F2027),

                      Color(0xff203A43),

                      Color(0xff2C5364),

                    ],


                    begin: Alignment.topLeft,

                    end: Alignment.bottomRight,


                  ),


                  borderRadius: BorderRadius.only(


                    bottomLeft: Radius.circular(35),

                    bottomRight: Radius.circular(35),


                  ),


                ),



                child: Column(


                  crossAxisAlignment: CrossAxisAlignment.start,


                  children: [



                    Row(


                      mainAxisAlignment: MainAxisAlignment.spaceBetween,


                      children: [



                        Column(


                          crossAxisAlignment: CrossAxisAlignment.start,


                          children: [



                            const Text(


                              "Good Morning 👋",


                              style: TextStyle(


                                color: Colors.white70,

                                fontSize: 15,


                              ),


                            ),




                            const SizedBox(height:5),




                            const Text(


                              "Chandra Prakash",


                              style: TextStyle(


                                color: Colors.white,

                                fontSize: 25,

                                fontWeight: FontWeight.bold,


                              ),


                            ),


                          ],


                        ),





                        CircleAvatar(


                          radius:25,


                          backgroundColor: Colors.white,


                          child: Icon(


                            Icons.person,


                            color: Color(0xff203A43),


                            size:30,


                          ),


                        )



                      ],


                    ),





                    const SizedBox(height:25),






                    // SEARCH


                    Container(


                      padding: const EdgeInsets.symmetric(horizontal:15),



                      decoration: BoxDecoration(


                        color: Colors.white,


                        borderRadius: BorderRadius.circular(20),


                      ),



                      child: const TextField(


                        decoration: InputDecoration(


                          hintText:
                          "Search food, drinks, shops...",


                          prefixIcon: Icon(Icons.search),


                          border: InputBorder.none,


                        ),


                      ),


                    ),




                  ],


                ),


              ),







              Padding(


                padding: const EdgeInsets.all(20),



                child: Column(


                  crossAxisAlignment: CrossAxisAlignment.start,


                  children: [




                    title("Categories"),




                    const SizedBox(height:15),





                    SizedBox(


                      height:110,


                      child: ListView(


                        scrollDirection: Axis.horizontal,


                        children: [


                          category("🍛","Food"),


                          category("🥤","Drinks"),


                          category("📚","Books"),


                          category("🎁","Gifts"),


                        ],


                      ),


                    ),







                    const SizedBox(height:30),






                    title("Campus Shops"),





                    const SizedBox(height:15),




                    shop(


                      "Main Food Court",

                      "Meals • Breakfast • Snacks",

                      Icons.restaurant,

                      Colors.orange,


                    ),




                    shop(


                      "Mini Food Court",

                      "Pizza • Burger • Fast Food",

                      Icons.fastfood,

                      Colors.red,


                    ),




                    shop(


                      "Juice Corner",

                      "Fresh Juice • Milk Shake",

                      Icons.local_drink,

                      Colors.green,


                    ),





                    shop(


                      "Stationery",

                      "Books • Xerox • Notes",

                      Icons.menu_book,

                      Colors.blue,


                    ),






                    const SizedBox(height:25),





                    aiCard(),





                    const SizedBox(height:20),





                    offerCard(),



                  ],


                ),


              )




            ],


          ),


        ),


      ),








      bottomNavigationBar: BottomNavigationBar(


        currentIndex:selectedIndex,


        type: BottomNavigationBarType.fixed,


        selectedItemColor: Colors.green,


        unselectedItemColor: Colors.grey,



        onTap:(index){


          setState(() {


            selectedIndex=index;


          });


        },



        items: const [



          BottomNavigationBarItem(

            icon: Icon(Icons.home),

            label:"Home",

          ),



          BottomNavigationBarItem(

            icon: Icon(Icons.search),

            label:"Search",

          ),



          BottomNavigationBarItem(

            icon: Icon(Icons.shopping_cart),

            label:"Cart",

          ),



          BottomNavigationBarItem(

            icon: Icon(Icons.receipt_long),

            label:"Orders",

          ),



          BottomNavigationBarItem(

            icon: Icon(Icons.person),

            label:"Profile",

          ),


        ],


      ),


    );


  }









  Widget title(String text){


    return Text(


      text,


      style: const TextStyle(


        fontSize:23,


        fontWeight:FontWeight.bold,


      ),


    );


  }









  Widget category(String emoji,String name){


    return Container(


      width:100,


      margin:const EdgeInsets.only(right:15),



      decoration:BoxDecoration(


        color:Colors.white,


        borderRadius:BorderRadius.circular(25),



        boxShadow:[


          BoxShadow(


            color:Colors.black12,


            blurRadius:10,


          )


        ],


      ),




      child:Column(


        mainAxisAlignment:MainAxisAlignment.center,


        children:[


          Text(


            emoji,


            style:const TextStyle(


              fontSize:35,


            ),


          ),



          Text(name),


        ],


      ),


    );


  }









  Widget shop(


      String name,

      String details,

      IconData icon,

      Color color,

      ){


    return Container(


      margin:const EdgeInsets.only(bottom:15),



      padding:const EdgeInsets.all(18),



      decoration:BoxDecoration(


        color:Colors.white,


        borderRadius:BorderRadius.circular(25),



        boxShadow:[


          BoxShadow(

            color:Colors.black12,

            blurRadius:10,

          )


        ],


      ),




      child:Row(


        children:[



          CircleAvatar(


            radius:30,


            backgroundColor:color.withOpacity(0.15),



            child:Icon(


              icon,


              color:color,


              size:30,


            ),


          ),





          const SizedBox(width:15),






          Expanded(


            child:Column(


              crossAxisAlignment:CrossAxisAlignment.start,


              children:[



                Text(


                  name,


                  style:const TextStyle(


                    fontSize:18,


                    fontWeight:FontWeight.bold,


                  ),


                ),




                Text(


                  details,


                  style:const TextStyle(


                    color:Colors.grey,


                  ),


                ),




                const Text(


                  "● Open Now",


                  style:TextStyle(


                    color:Colors.green,


                  ),


                )



              ],


            ),


          ),





          const Icon(Icons.arrow_forward_ios,size:18),



        ],


      ),


    );


  }









  Widget aiCard(){


    return Container(


      padding:const EdgeInsets.all(20),



      decoration:BoxDecoration(


        gradient:const LinearGradient(


          colors:[


            Color(0xff141E30),

            Color(0xff243B55),


          ],


        ),



        borderRadius:BorderRadius.circular(25),


      ),





      child:Row(


        children:[



          const Icon(


            Icons.smart_toy,


            color:Colors.white,


            size:45,


          ),




          const SizedBox(width:15),





          const Expanded(


            child:Column(


              crossAxisAlignment:CrossAxisAlignment.start,


              children:[


                Text(


                  "AI Food Assistant 🤖",


                  style:TextStyle(


                    color:Colors.white,


                    fontSize:18,


                    fontWeight:FontWeight.bold,


                  ),


                ),




                Text(


                  "Today try Hot Coffee ☕",


                  style:TextStyle(


                    color:Colors.white70,


                  ),


                ),



              ],


            ),


          )



        ],


      ),


    );


  }









  Widget offerCard(){


    return Container(


      padding:const EdgeInsets.all(20),



      decoration:BoxDecoration(


        color:Colors.green,


        borderRadius:BorderRadius.circular(25),


      ),



      child:const Row(


        children:[



          Icon(


            Icons.local_offer,


            color:Colors.white,

          ),




          SizedBox(width:15),





          Text(


            "10% OFF on first order 🎉",


            style:TextStyle(


              color:Colors.white,


              fontSize:17,


              fontWeight:FontWeight.bold,


            ),


          )


        ],


      ),


    );


  }


}