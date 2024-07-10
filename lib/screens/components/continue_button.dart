import 'package:flutter/material.dart';

import '../../widgets/button.dart';

Container continueButton(var currentPhase, Function changeStateValue) {
  return Container(
      child: CustomButton(
    label: "Continue",
    onPressed: () {
      changeStateValue();
    },
  ));
}
