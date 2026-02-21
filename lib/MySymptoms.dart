import 'package:flutter/material.dart';
import 'package:user/main.dart';

class Mysymptoms extends StatefulWidget {
  const Mysymptoms({super.key});

  @override
  State<Mysymptoms> createState() => _MysymptomsState();
}

class _MysymptomsState extends State<Mysymptoms> {
  TextEditingController _symptom=TextEditingController();
      Future<void> insert()
  async{
    try {
      String Symptom=_symptom.text;
      await supabase.from('tbl_symptom').insert({
        'symptom_name':Symptom,
        
      });
      print(Symptom);
      _symptom.clear();
    } catch (e) {
      print(e);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Form(child: 
        Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              Text("SYMPTOMS",style: TextStyle(fontSize: 30),),
              SizedBox(height: 80,),
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: TextFormField(
                  controller: _symptom,
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    label: Text("Symptoms"),
                    labelStyle: TextStyle(color: const Color.fromARGB(127, 0, 0, 0)),
                    border: OutlineInputBorder()
                  ),
                ),
              ),
              
              ElevatedButton(onPressed: (){
                insert();
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
               child: Text("SUBMIT",style: TextStyle(color: Colors.white))),
            ],
          ),
          
        )),
      ),
    );
  }
}