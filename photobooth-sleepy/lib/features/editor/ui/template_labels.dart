import '../../templates/models/template.dart';

String templateStatusLabel(TemplateStatus status) => switch (status) {
      TemplateStatus.draft => 'Draft',
      TemplateStatus.published => 'Published',
      TemplateStatus.disabled => 'Disabled',
    };

String templateAccessLabel(TemplateAccess access) => switch (access) {
      TemplateAccess.user => 'User Login',
      TemplateAccess.guest => 'Guest dan User',
    };
