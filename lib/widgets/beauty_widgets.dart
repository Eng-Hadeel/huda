import 'package:flutter/material.dart';

const rose = Color(0xffb76e79);
const ink = Color(0xff513b3a);

class BeautyButton extends StatelessWidget {
  final String text; final VoidCallback onPressed; final bool outlined;
  const BeautyButton({super.key, required this.text, required this.onPressed, this.outlined=false});
  @override Widget build(BuildContext context) => SizedBox(width:double.infinity, height:48,
    child: outlined ? OutlinedButton(onPressed:onPressed, style:OutlinedButton.styleFrom(foregroundColor:rose, side:const BorderSide(color:rose)), child:Text(text))
      : ElevatedButton(onPressed:onPressed, style:ElevatedButton.styleFrom(backgroundColor:rose, foregroundColor:Colors.white, shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))), child:Text(text)));
}

class BeautyField extends StatelessWidget {
  final TextEditingController controller; final String label; final bool obscure; final TextInputType keyboardType;
  const BeautyField({super.key, required this.controller, required this.label, this.obscure=false, this.keyboardType=TextInputType.text});
  @override Widget build(BuildContext context) => Padding(padding:const EdgeInsets.only(bottom:13), child:TextField(controller:controller, obscureText:obscure, keyboardType:keyboardType,
    decoration:InputDecoration(labelText:label, filled:true, fillColor:Colors.white, border:OutlineInputBorder(borderRadius:BorderRadius.circular(12), borderSide:BorderSide.none), focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12), borderSide:const BorderSide(color:rose)))));
}
