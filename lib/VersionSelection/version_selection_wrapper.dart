import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ezhrm/VersionSelection/bloc/version_selection_bloc.dart';
import 'package:ezhrm/VersionSelection/screen/version_selection_screen.dart';
import 'package:ezhrm/Premium/Dependency_Injection/dependency_injection.dart';

class VersionSelectionWrapper extends StatelessWidget {
  const VersionSelectionWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<VersionSelectionBloc>(),
      child: const VersionSelectionScreen(),
    );
  }
}
