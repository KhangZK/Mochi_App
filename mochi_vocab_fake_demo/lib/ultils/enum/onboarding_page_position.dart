import 'package:easy_localization/easy_localization.dart';

enum OnboardingPagePosition{
  page1,
  page2,
  // page3
}
extension OnboardingPagePositionExtension on OnboardingPagePosition{
  // Trả về image cho 3 page.
  String onboardingPageImage(){
    switch (this){
      case OnboardingPagePosition.page1:
        return 'assets/icons/books.png';
      case OnboardingPagePosition.page2:
        return 'assets/icons/translate.png';
      // case OnboardingPagePosition.page3:
      //   return 'assets/icons/translate.png';
    }
  }

  String onboardingPageTitle(){
    switch (this){
      case OnboardingPagePosition.page1:
        return 'onboarding_page_title_page1'.tr();
      case OnboardingPagePosition.page2:
        return 'onboarding_page_title_page2'.tr();
      // case OnboardingPagePosition.page3:
      //   return 'onboarding_page_title_page3';
    }
  }

  String onboardingPageContent(){
    switch (this){
      case OnboardingPagePosition.page1:
        return "onboarding_page_content_page1".tr();
      case OnboardingPagePosition.page2:
        return "onboarding_page_content_page2".tr();
      // case OnboardingPagePosition.page3:
      //   return 'You can organize your daily tasks by adding your tasks into separate categories';
    }
  }
}