enum PublicWebsiteCommand {
  countries('country'),
  states('states', 'country_id'),
  cities('cities', 'state_id'),
  securityQuestions('security_questions'),
  discoverySources('findus'),
  faqs('faq_list'),
  pageDescription('get_page_description', 'page_type'),
  pageDescriptions('get_all_page_descriptions'),
  domainLink('get_domain_link', 'domain_code'),
  brand('config_brand', 'domain');

  const PublicWebsiteCommand(this.command, [this.parameter]);

  final String command;
  final String? parameter;
}

class PublicWebsiteRequest {
  const PublicWebsiteRequest.countries()
    : this._(PublicWebsiteCommand.countries);
  const PublicWebsiteRequest.states(String countryId)
    : this._(PublicWebsiteCommand.states, countryId);
  const PublicWebsiteRequest.cities(String stateId)
    : this._(PublicWebsiteCommand.cities, stateId);
  const PublicWebsiteRequest.securityQuestions()
    : this._(PublicWebsiteCommand.securityQuestions);
  const PublicWebsiteRequest.discoverySources()
    : this._(PublicWebsiteCommand.discoverySources);
  const PublicWebsiteRequest.faqs() : this._(PublicWebsiteCommand.faqs);
  const PublicWebsiteRequest.pageDescription(String pageType)
    : this._(PublicWebsiteCommand.pageDescription, pageType);
  const PublicWebsiteRequest.pageDescriptions()
    : this._(PublicWebsiteCommand.pageDescriptions);
  const PublicWebsiteRequest.domainLink(String domainCode)
    : this._(PublicWebsiteCommand.domainLink, domainCode);
  const PublicWebsiteRequest.brand(String domain)
    : this._(PublicWebsiteCommand.brand, domain);

  const PublicWebsiteRequest._(this.command, [this.argument]);

  final PublicWebsiteCommand command;
  final String? argument;

  Map<String, dynamic> toJson() {
    final parameter = command.parameter;
    final value = argument?.trim();
    if (parameter != null && (value == null || value.isEmpty)) {
      throw ArgumentError.value(argument, parameter, 'A value is required.');
    }
    return {
      'process': 'au_mobile_website',
      'cmd': command.command,
      ?parameter: value,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PublicWebsiteRequest &&
      command == other.command &&
      argument == other.argument;

  @override
  int get hashCode => Object.hash(command, argument);
}
