import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/bindings/create_post.binding.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/bindings/feed.binding.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/view/create_post.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/feed/view/feed.dart';
import 'package:app_colabora_unimedjp/app/modules/collaborator/tabs-home/bidings/tabs_home_collaborator.bind.dart';
import 'package:app_colabora_unimedjp/app/modules/game/share-app/bindings/share_app.bind.dart';
import 'package:app_colabora_unimedjp/app/modules/game/share-app/view/share_app.dart';
import 'package:get/get.dart';

import '../config/colors/colors.dart';
import '../modules/auth/login/bindings/login.bind.dart';
import '../modules/auth/login/view/intro_app.dart';
import '../modules/auth/login/view/login.dart';
import '../modules/auth/not-found/not_found.page.dart';
import '../modules/auth/permissions/bindings/permissions.bind.dart';
import '../modules/auth/permissions/view/permissions.dart';
import '../modules/auth/splash/bindings/splash.bind.dart';
import '../modules/auth/splash/view/splash.dart';
import '../modules/collaborator/calendar-module/calendar-events/bindings/calendar_events.bind.dart';
import '../modules/collaborator/calendar-module/calendar-events/view/calendar_events.dart';
import '../modules/collaborator/central-downloads/bindings/central_downloads.bind.dart';
import '../modules/collaborator/central-downloads/view/central_downloads.dart';
import '../modules/collaborator/classifieds/bindings/classifieds.bind.dart';
import '../modules/collaborator/classifieds/view/classified_form.dart';
import '../modules/collaborator/classifieds/view/classifieds.dart';
import '../modules/collaborator/food_donations/bindings/food_donations.bind.dart';
import '../modules/collaborator/food_donations/view/donate.dart';
import '../modules/collaborator/food_donations/view/food_donations.dart';
import '../modules/collaborator/colleagues/bindings/colleagues.bind.dart';
import '../modules/collaborator/colleagues/view/colleague_follows.dart';
import '../modules/collaborator/colleagues/view/colleague_profile.dart';
import '../modules/collaborator/colleagues/view/colleagues_search.dart';
import '../modules/collaborator/quiz_game/bindings/quiz_game.bind.dart';
import '../modules/collaborator/quiz_game/view/quiz_courses.dart';
import '../modules/collaborator/quiz_game/view/quiz_path.dart';
import '../modules/collaborator/quiz_game/view/quiz_play.dart';
import '../modules/collaborator/club/bindings/club.bind.dart';
import '../modules/collaborator/club/view/club.dart';
import '../modules/collaborator/exams/bind/exams.bind.dart';
import '../modules/collaborator/exams/view/exams.dart';
import '../modules/collaborator/faq/bindings/faq.bind.dart';
import '../modules/collaborator/faq/view/faq.dart';
import '../modules/collaborator/home/bindings/home_colaborator.bind.dart';
import '../modules/collaborator/home/view/home_collaborator.dart';
import '../modules/collaborator/jobportal/bindings/jobportal.bind.dart';
import '../modules/collaborator/jobportal/view/application_details.dart';
import '../modules/collaborator/jobportal/view/application_review.dart';
import '../modules/collaborator/jobportal/view/application_success.dart';
import '../modules/collaborator/jobportal/view/applications_list.dart';
import '../modules/collaborator/jobportal/view/career_course_form.dart';
import '../modules/collaborator/jobportal/view/career_courses_list.dart';
import '../modules/collaborator/jobportal/view/career_education_form.dart';
import '../modules/collaborator/jobportal/view/career_education_list.dart';
import '../modules/collaborator/jobportal/view/career_experience_form.dart';
import '../modules/collaborator/jobportal/view/career_experience_list.dart';
import '../modules/collaborator/jobportal/view/career_interests.dart';
import '../modules/collaborator/jobportal/view/career_languages.dart';
import '../modules/collaborator/jobportal/view/career_profile_hub.dart';
import '../modules/collaborator/jobportal/view/career_profile_personal_form.dart';
import '../modules/collaborator/jobportal/view/career_skills.dart';
import '../modules/collaborator/jobportal/view/coordinator_talents.dart';
import '../modules/collaborator/jobportal/view/future_opportunities.dart';
import '../modules/collaborator/jobportal/view/job_details.dart';
import '../modules/collaborator/jobportal/view/job_list.dart';
import '../modules/collaborator/jobportal/view/jobportal_home.dart';
import '../modules/collaborator/jobportal/view/recommended_jobs.dart';
import '../modules/collaborator/jobportal/view/talent_curriculum.dart';
import '../modules/collaborator/library-module/detail-gallery/bindings/detail_gallery.bind.dart';
import '../modules/collaborator/library-module/detail-gallery/view/detail_gallery.dart';
import '../modules/collaborator/library-module/detail-notice/bindings/detail_notice.bind.dart';
import '../modules/collaborator/library-module/detail-notice/view/detail_notice.dart';
import '../modules/collaborator/library-module/library/bindings/library.bind.dart';
import '../modules/collaborator/library-module/library/bindings/list_gallerys.bind.dart';
import '../modules/collaborator/library-module/library/bindings/list_movies.bind.dart';
import '../modules/collaborator/library-module/library/bindings/list_musics.bind.dart';
import '../modules/collaborator/library-module/library/bindings/list_notices.bind.dart';
import '../modules/collaborator/library-module/library/view/library.dart';
import '../modules/collaborator/library-module/library/view/list_gallerys.dart';
import '../modules/collaborator/library-module/library/view/list_movies.dart';
import '../modules/collaborator/library-module/library/view/list_musics.dart';
import '../modules/collaborator/library-module/library/view/list_notices.dart';
import '../modules/collaborator/mentalmed/bindings/mentalmed.bind.dart';
import '../modules/collaborator/mentalmed/view/mentalmed.dart';
import '../modules/collaborator/menu/bindings/menu.bind.dart';
import '../modules/collaborator/menu/view/menu_collaborator.dart';
import '../modules/collaborator/menu/view/menu_pj.dart';
import '../modules/collaborator/mydata/bindings/mydata.bind.dart';
import '../modules/collaborator/mydata/view/mydata.dart';
import '../modules/collaborator/notifications/bindings/notifications.bind.dart';
import '../modules/collaborator/notifications/view/notifications.dart';
import '../modules/collaborator/profile/bindings/profile.bind.dart';
import '../modules/collaborator/profile/view/profile.dart';
import '../modules/collaborator/projects/bindings/projects.bind.dart';
import '../modules/collaborator/projects/view/projects.dart';
import '../modules/collaborator/tabs-home/controller/tabs_controller.dart';
import '../modules/collaborator/tickets/bindings/tickets.bind.dart';
import '../modules/collaborator/tickets/view/tickets.dart';
import '../modules/collaborator/update-profile/binds/update_profile.bind.dart';
import '../modules/collaborator/update-profile/view/update_profile.dart';
import '../modules/collaborator/vaccines/bind/vacinnes.bind.dart';
import '../modules/collaborator/vaccines/view/list_vaccines.dart';
import '../modules/game/attendance/bindings/attendance.bind.dart';
import '../modules/game/attendance/view/attendance.dart';
import '../modules/game/checkin/bindings/checkin.bind.dart';
import '../modules/game/checkin/view/checkin.dart';
import '../modules/game/conquest/bindings/conquest.bind.dart';
import '../modules/game/conquest/view/conquest.dart';
import '../modules/game/create-challenge/bindings/create_challenge.bind.dart';
import '../modules/game/create-challenge/view/create_challenge.dart';
import '../modules/game/historic/bindings/historic.bind.dart';
import '../modules/game/historic/view/historic.dart';
import '../modules/game/monthly-challenge/bind/monthly_challenge.bind.dart';
import '../modules/game/monthly-challenge/view/monthly_challenge.dart';
import '../modules/game/points/bindings/points.bind.dart';
import '../modules/game/points/view/points.dart';
import '../modules/game/questionnaire-module/bindings/questionnaire.bind.dart';
import '../modules/game/questionnaire-module/view/feedback_question.dart';
import '../modules/game/questionnaire-module/view/intro_questionnaire.dart';
import '../modules/game/questionnaire-module/view/question.dart';
import '../modules/game/questionnaire-module/view/questionnaire.dart';
import '../modules/game/ranking/bindings/ranking.bind.dart';
import '../modules/game/ranking/view/ranking.dart';
import '../modules/game/rewards-module/detail_reward/bindings/detail.binde.dart';
import '../modules/game/rewards-module/detail_reward/detail_reward.dart';
import '../modules/game/rewards-module/rewards/bindings/rewards.bind.dart';
import '../modules/game/rewards-module/rewards/view/rewards.dart';
import '../modules/game/share-idea/bindings/share_your_idea.bind.dart';
import '../modules/game/share-idea/view/share_your_idea.dart';
import '../routers/app_routers.dart';

const animation = Transition.circularReveal;
const timeAnimation = 300;

class AppPages {
  static final routes = [
    GetPage(
      name: RoutesApp.SPLASH,
      page: () => SplashPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: SplashBinding(),
    ),
    GetPage(
      name: RoutesApp.PERMISSOES,
      page: () => PermissionsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: PermissionsBinding(),
    ),
    GetPage(
      name: RoutesApp.LOGIN,
      page: () => LoginPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: LoginBinding(),
    ),
    GetPage(
      name: RoutesApp.INTRO_APP,
      page: () => IntroAppModal(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
    ),
    GetPage(
      name: RoutesApp.INTRO_APP_PJ,
      page: () => IntroAppModal(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
    ),
    GetPage(
      name: RoutesApp.TABS_MENU_COLLABORATOR,
      bindings: [
        TabsHomeCollaboratorBinding(),
        HomeCollaboratorBinding(),
        ProfileBinding(),
        QuestionnaireBinding(),
        LibraryBinding(),
        FeedBinding(),
      ],
      page: () {
        return TabsController(
          selectedColor: AppColor.primary,
          unselectedColor: AppColor.highlight6,
          backgroundColor: AppColor.background,
          items: [
            TabItemData(
              icon: 'tab_home.svg',
              label: 'Início',
              page: HomeCollaboratorPage(),
            ),
            TabItemData(
              icon: 'tab_biblioteca.svg',
              label: 'Feed',
              page: FeedPage(),
            ),
            TabItemData(
              icon: 'tab_questionario.svg',
              label: 'Questionário',
              page: QuestionnairePage(),
            ),
            TabItemData(
              icon: 'tab_perfil.svg',
              label: 'Perfil',
              page: ProfilePage(),
            ),
          ],
        );
      },
      transition: Transition.circularReveal,
      transitionDuration: const Duration(milliseconds: 1000),
      preventDuplicates: true,
    ),
    GetPage(
      name: RoutesApp.TABS_MENU_PJ,
      bindings: [
        TabsHomeCollaboratorBinding(),
        LibraryBinding(),
        MenuBinding(),
        ListNoticesBinding(),
        DetailNoticeBinding(),
        ListMusicsBinding(),
        ListMoviesBinding(),
        ListGallerysBinding(),
        DetailGalleryBinding(),
        FeedBinding(),
      ],
      page: () {
        return TabsController(
          selectedColor: AppColor.primary,
          unselectedColor: AppColor.highlight6,
          backgroundColor: AppColor.background,
          items: [
            TabItemData(
              icon: 'tab_biblioteca.svg',
              label: 'Feed',
              page: FeedPage(),
            ),
            TabItemData(
              icon: 'tab_perfil.svg',
              label: 'Menu',
              page: MenuPJPage(),
            ),
          ],
        );
      },
      transition: Transition.circularReveal,
      transitionDuration: const Duration(milliseconds: 1000),
      preventDuplicates: true,
    ),
    GetPage(
      name: RoutesApp.FEED,
      page: () => FeedPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: FeedBinding(),
    ),
    GetPage(
      name: RoutesApp.CREATE_POST_FEED,
      page: () => CreatePostPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: CreatePostBinding(),
    ),
    GetPage(
      name: RoutesApp.BIBLIOTECA,
      page: () => LibraryPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: LibraryBinding(),
    ),
    GetPage(
      name: RoutesApp.VACINAS,
      page: () => ListVaccinesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: VaccinesBinding(),
    ),
    GetPage(
      name: RoutesApp.EXAMES,
      page: () => ExamsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ExamsBinding(),
    ),
    GetPage(
      name: RoutesApp.LISTA_NOTICIAS,
      page: () => ListNoticesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ListNoticesBinding(),
    ),
    GetPage(
      name: RoutesApp.DETALHES_NOTICIA,
      page: () => DetailNoticePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: DetailNoticeBinding(),
    ),
    GetPage(
      name: RoutesApp.LISTA_MUSICAS,
      page: () => ListMusicsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ListMusicsBinding(),
    ),
    GetPage(
      name: RoutesApp.LISTA_VIDEOS,
      page: () => ListMoviesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ListMoviesBinding(),
    ),
    GetPage(
      name: RoutesApp.LISTA_GALERIAS,
      page: () => ListGallerysPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ListGallerysBinding(),
    ),
    GetPage(
      name: RoutesApp.DETALHES_GALERIAS,
      page: () => DetailGalleryPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: DetailGalleryBinding(),
    ),
    GetPage(
      name: RoutesApp.PERFIL,
      page: () => ProfilePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: RoutesApp.MENU,
      page: () => MenuCollaboratorPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: MenuBinding(),
    ),
    GetPage(
      name: RoutesApp.DESAFIO_MENSAL,
      page: () => MonthlyChallengePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: MonthlyChallengeBinding(),
    ),
    GetPage(
      name: RoutesApp.CRIAR_DESAFIO_MENSAL,
      page: () => CreateChallengePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: CreateChallengeBinding(),
    ),
    GetPage(
      name: RoutesApp.CHECKIN,
      page: () => CheckInPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: CheckInBinding(),
    ),
    GetPage(
      name: RoutesApp.COMPROMETIMENTO,
      page: () => AttendancePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: AttendanceBinding(),
    ),
    GetPage(
      name: RoutesApp.RECOMPENSAS,
      page: () => RewardsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: RewardsBinding(),
    ),
    GetPage(
      name: RoutesApp.DETALHES_RECOMPENSA,
      page: () => DetailRewardPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: DetailRewardBinding(),
    ),
    GetPage(
      name: RoutesApp.HISTORICO,
      page: () => HistoricPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: HistoricBinding(),
    ),
    GetPage(
      name: RoutesApp.RANKING,
      page: () => RankingPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: RankingBinding(),
    ),
    GetPage(
      name: RoutesApp.CONQUISTAS,
      page: () => ConquestPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ConquestBinding(),
    ),
    GetPage(
      name: RoutesApp.INTRO_QUESTIONARIO,
      page: () => IntroQuestionnaire(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      children: [
        GetPage(
          name: RoutesApp.QUESTAO,
          page: () => QuestionPage(),
          transition: animation,
          transitionDuration: const Duration(milliseconds: timeAnimation),
        ),
        GetPage(
          name: RoutesApp.FEEDBACK_QUESTAO,
          page: () => FeedbackQuestion(),
          transition: animation,
          transitionDuration: const Duration(milliseconds: timeAnimation),
        ),
      ],
    ),
    GetPage(
      name: RoutesApp.COMPARTILHE_SUA_IDEIA,
      page: () => ShareYourIdeaPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ShareIdeaBinding(),
    ),
    GetPage(
      name: RoutesApp.COMPARTILHAR_APP,
      page: () => ShareAppPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ShareAppBinding(),
    ),
    GetPage(
      name: RoutesApp.FAQ,
      page: () => FaqPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: FaqBinding(),
    ),
    GetPage(
      name: RoutesApp.PONTOS,
      page: () => PointsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: PointsBinding(),
    ),
    GetPage(
      name: RoutesApp.INEXISTENTE,
      page: () => NotFoundPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
    ),
    GetPage(
      name: RoutesApp.MENTALMED,
      page: () => MentalMedPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: MentalMedBinding(),
    ),
    GetPage(
      name: RoutesApp.ATUALIZACAO_CADASTRAL,
      page: () => UpdateProfilePage(isInitApp: false),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: UpdateProfileBinding(),
    ),
    GetPage(
      name: RoutesApp.TICKETS,
      page: () => TicketsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: TicketsBinding(),
    ),
    GetPage(
      name: RoutesApp.NOTIFICACOES,
      page: () => NotificationsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: RoutesApp.MEUS_DADOS,
      page: () => MyDataPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: MyDataBinding(),
    ),
    GetPage(
      name: RoutesApp.PROJETOS,
      page: () => ProjectsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ProjectsBinding(),
    ),
    GetPage(
      name: RoutesApp.CALENDARIO_EVENTOS,
      page: () => CalendarEventsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: CalendarEventsBinding(),
    ),
    GetPage(
      name: RoutesApp.CLUB,
      page: () => ClubPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ClubBinding(),
    ),
    GetPage(
      name: RoutesApp.CLASSIFIEDS,
      page: () => const ClassifiedsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ClassifiedsBinding(),
    ),
    GetPage(
      name: RoutesApp.CLASSIFIEDS_FORM,
      page: () => const ClassifiedFormPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ClassifiedFormBinding(),
    ),
    GetPage(
      name: RoutesApp.FOOD_DONATIONS,
      page: () => const FoodDonationsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: FoodDonationsBinding(),
    ),
    GetPage(
      name: RoutesApp.FOOD_DONATIONS_DONATE,
      page: () => const DonatePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: DonateBinding(),
    ),
    GetPage(
      name: RoutesApp.QUIZ_GAME,
      page: () => const QuizCoursesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: QuizCoursesBinding(),
    ),
    GetPage(
      name: RoutesApp.QUIZ_GAME_PATH,
      page: () => const QuizPathPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: QuizPathBinding(),
    ),
    GetPage(
      name: RoutesApp.QUIZ_GAME_PLAY,
      page: () => const QuizPlayPage(),
      transition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: QuizPlayBinding(),
    ),
    GetPage(
      name: RoutesApp.COLLEAGUES,
      page: () => const ColleaguesSearchPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: ColleaguesSearchBinding(),
    ),
    GetPage(
      name: RoutesApp.COLLEAGUE_PROFILE,
      page: () => const ColleagueProfilePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
    ),
    GetPage(
      name: RoutesApp.COLLEAGUE_FOLLOWS,
      page: () => const ColleagueFollowsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
    ),
    GetPage(
      name: RoutesApp.CENTRAL_DOWNLOADS,
      page: () => CentralDownloadsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: CentralDownloadsBinding(),
    ),

    GetPage(
      name: RoutesApp.JOBPORTAL_HOME,
      page: () => const JobPortalHomePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_JOBS,
      page: () => const JobListPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_RECOMMENDED,
      page: () => const RecommendedJobsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_JOB_DETAILS,
      page: () => const JobDetailsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_PROFILE,
      page: () => const CareerProfileHubPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_PROFILE_PERSONAL_FORM,
      page: () => const CareerProfilePersonalFormPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_EXPERIENCE_LIST,
      page: () => const CareerExperienceListPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_EXPERIENCE_FORM,
      page: () => const CareerExperienceFormPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_EDUCATION_LIST,
      page: () => const CareerEducationListPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_EDUCATION_FORM,
      page: () => const CareerEducationFormPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_COURSES_LIST,
      page: () => const CareerCoursesListPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_COURSE_FORM,
      page: () => const CareerCourseFormPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_SKILLS,
      page: () => const CareerSkillsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_LANGUAGES,
      page: () => const CareerLanguagesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_INTERESTS,
      page: () => const CareerInterestsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_APPLICATIONS,
      page: () => const ApplicationsListPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_APPLICATION_DETAILS,
      page: () => const ApplicationDetailsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_FUTURE_OPPORTUNITIES,
      page: () => const FutureOpportunitiesPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_APPLICATION_REVIEW,
      page: () => const ApplicationReviewPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.DOAR,
      page: () => const DonatePage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: DonateBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_APPLICATION_SUCCESS,
      page: () => const ApplicationSuccessPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_COORDINATOR_TALENTS,
      page: () => const CoordinatorTalentsPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
    GetPage(
      name: RoutesApp.JOBPORTAL_TALENT_CURRICULUM,
      page: () => const TalentCurriculumPage(),
      transition: animation,
      transitionDuration: const Duration(milliseconds: timeAnimation),
      binding: JobPortalBinding(),
    ),
  ];
}
