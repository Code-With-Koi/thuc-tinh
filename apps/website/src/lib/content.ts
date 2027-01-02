import type { Locale, PageSlug } from './site.ts';

export type FaqItem = {
  question: string;
  answer: string;
};

export type SectionCopy = {
  title: string;
  paragraphs?: string[];
  bullets?: string[];
};

export type InformationPageCopy = {
  title: string;
  description: string;
  intro: string;
  sections: SectionCopy[];
  faqs?: FaqItem[];
};

export type HomeCopy = {
  eyebrow: string;
  title: string;
  description: string;
  primaryAction: string;
  secondaryAction: string;
  systemLabel: string;
  systemStatus: string;
  systemMessage: string;
  systemHint: string;
  processEyebrow: string;
  processTitle: string;
  processDescription: string;
  steps: { number: string; title: string; description: string }[];
  statsEyebrow: string;
  statsTitle: string;
  stats: { code: string; label: string; description: string }[];
  featuresEyebrow: string;
  featuresTitle: string;
  featuresDescription: string;
  features: { title: string; description: string }[];
  audienceTitle: string;
  audienceDescription: string;
  faqEyebrow: string;
  faqTitle: string;
  faqLink: string;
  faqs: FaqItem[];
};

export type LocaleCopy = {
  languageName: string;
  previewNotice: string;
  brandTagline: string;
  navigation: Record<Exclude<PageSlug, 'home'>, string>;
  footerDescription: string;
  footerLegal: string;
  home: HomeCopy;
  pages: Record<Exclude<PageSlug, 'home'>, InformationPageCopy>;
  notFound: { title: string; description: string; homeAction: string };
};

const viFaqs: FaqItem[] = [
  {
    question: 'Thức Tỉnh là ứng dụng gì?',
    answer:
      'Đây là ý tưởng ứng dụng biến mục tiêu đời thực thành nhiệm vụ RPG, ghi nhận tiến trình nhân vật và mở truyện. Tình trạng phát hành và liên kết tải ứng dụng chưa được xác nhận.',
  },
  {
    question: 'Ứng dụng có dành cho mọi lứa tuổi không?',
    answer:
      'Sản phẩm được định hướng cho người dùng từ 16 tuổi. Nội dung và quy trình sử dụng vẫn cần được rà soát trước khi công bố.',
  },
  {
    question: 'Nhiệm vụ có gây hại hoặc liên quan đến tiền không?',
    answer:
      'Nguyên tắc sản phẩm loại trừ nhịn ăn, tập quá sức, mất ngủ, thử thách mạo hiểm và hành vi phạm pháp. Ứng dụng không giữ tiền; nội dung tài chính chỉ là ghi nhận, không phải giao dịch.',
  },
  {
    question: 'Tôi liên hệ hỗ trợ ở đâu?',
    answer:
      'Kênh hỗ trợ chưa được chủ dự án xác nhận. Thông tin liên hệ sẽ được bổ sung trước khi website được công bố.',
  },
];

const enFaqs: FaqItem[] = [
  {
    question: 'What is Thức Tỉnh?',
    answer:
      'It is a planned app that turns real-life goals into RPG-style quests, records character progress, and unlocks stories. Release status and download links have not been confirmed.',
  },
  {
    question: 'Is the app for all ages?',
    answer:
      'The product is intended for people aged 16 and older. Its content and user flows still require review before publication.',
  },
  {
    question: 'Can quests be harmful or involve money?',
    answer:
      'Product principles exclude fasting, excessive exercise, sleep deprivation, dangerous challenges, and illegal activity. The app does not hold money; financial content is for tracking only, not transactions.',
  },
  {
    question: 'How can I contact support?',
    answer:
      'A support channel has not yet been confirmed by the project owner. Contact information will be added before the website is published.',
  },
];

const viPages: LocaleCopy['pages'] = {
  about: {
    title: 'Thông tin ứng dụng',
    description: 'Mục tiêu sản phẩm và vòng lặp RPG đời thực của Thức Tỉnh.',
    intro:
      'Thức Tỉnh là dự án ứng dụng giúp biến mục tiêu đời thực thành những bước nhỏ có thể ghi nhận, với cảm hứng từ cảm giác một “Hệ thống” đang đồng hành cùng người chơi.',
    sections: [
      {
        title: 'Vòng lặp cốt lõi',
        paragraphs: [
          'Người dùng nhận nhiệm vụ phù hợp, hoàn thành hoạt động đời thực để ghi nhận tiến trình nhân vật, rồi dần mở khóa nội dung truyện.',
        ],
      },
      {
        title: 'Phạm vi MVP dự kiến',
        bullets: [
          'Khảo sát/status cùng ba chỉ số STR, INT và FIN.',
          'Danh mục dự kiến 60–80 nhiệm vụ, XP, cấp độ và chương truyện đầu tiên.',
          'Đếm bước và nhắc việc để hỗ trợ nhịp sinh hoạt.',
        ],
      },
      {
        title: 'Thiết kế an toàn và nguyên bản',
        paragraphs: [
          'Nhiệm vụ không khuyến khích nhịn ăn, tập quá sức, mất ngủ, hành vi mạo hiểm hoặc vi phạm pháp luật. Nhận diện “Hệ thống” được tạo riêng cho dự án, không sử dụng nhân vật hay tài sản trí tuệ của tác phẩm có sẵn.',
          'Website chưa xác nhận trạng thái phát hành, phiên bản hoặc liên kết cửa hàng; các mục này sẽ chỉ xuất hiện khi được chủ dự án duyệt.',
        ],
      },
    ],
  },
  terms: {
    title: 'Điều khoản sử dụng',
    description: 'Bản nháp điều khoản sử dụng Thức Tỉnh, chờ chủ dự án rà soát.',
    intro:
      'BẢN NHÁP — nội dung dưới đây chưa được duyệt để công bố, chưa xác định ngày hiệu lực và không thay thế tư vấn pháp lý.',
    sections: [
      {
        title: 'Tình trạng và phạm vi',
        paragraphs: [
          'Đây là khung nội dung để chủ dự án rà soát cùng implementation thực tế. Đơn vị cung cấp dịch vụ, ngày hiệu lực, luật áp dụng và quy trình hỗ trợ chưa được xác nhận; không sử dụng bản nháp này như điều khoản đang có hiệu lực.',
        ],
      },
      {
        title: 'Đối tượng sử dụng',
        paragraphs: [
          'Sản phẩm được định hướng cho người dùng từ 16 tuổi. Cách xác nhận độ tuổi và các điều kiện sử dụng cụ thể cần được đối chiếu với phiên bản ứng dụng trước khi công bố.',
        ],
      },
      {
        title: 'Nhiệm vụ và an toàn',
        paragraphs: [
          'Nguyên tắc sản phẩm không cho phép nhiệm vụ nhịn ăn, tập quá sức, mất ngủ, thử thách mạo hiểm hoặc hành vi phạm pháp. Nội dung cuối cùng và hướng xử lý nhiệm vụ không phù hợp cần được chủ dự án duyệt.',
        ],
      },
      {
        title: 'Tính năng và giao dịch',
        paragraphs: [
          'Bang hội, xếp hạng, thanh toán, nhiệm vụ tự tạo và AI sinh nhiệm vụ lúc chạy nằm ngoài MVP đã mô tả. “Bỏ heo” (nếu được dùng) chỉ là ghi nhận, ứng dụng không giữ tiền. Phạm vi này cần được kiểm tra lại trước mỗi lần phát hành.',
        ],
      },
      {
        title: 'Liên hệ và thay đổi',
        paragraphs: [
          'Kênh hỗ trợ, thông tin đơn vị vận hành và quy trình thông báo thay đổi chưa được chốt. Chủ dự án cần bổ sung và duyệt các nội dung này trước khi bản điều khoản được công bố.',
        ],
      },
    ],
  },
  'privacy-policy': {
    title: 'Chính sách quyền riêng tư',
    description: 'Bản nháp quyền riêng tư Thức Tỉnh, còn chờ kiểm kê dữ liệu và hosting.',
    intro:
      'BẢN NHÁP — chưa phải chính sách quyền riêng tư hoàn chỉnh. Không công bố trang này như thông báo pháp lý cho đến khi dữ liệu ứng dụng và cấu hình hosting được rà soát.',
    sections: [
      {
        title: 'Website trong workspace hiện tại',
        paragraphs: [
          'Mã website hiện không tích hợp tài khoản, Supabase, biểu mẫu, analytics, quảng cáo hay cookie theo dõi. Cấu hình hosting chưa được chọn; access log, retention và nhà cung cấp cần được xác minh trước release.',
        ],
      },
      {
        title: 'Ứng dụng di động',
        paragraphs: [
          'MVP dự kiến có tài khoản, tiến trình nhiệm vụ, đếm bước và nhắc việc. Đây là mô tả phạm vi sản phẩm, không phải danh mục dữ liệu đã kiểm kê; cần đối chiếu luồng app/backend thực tế, mục đích, cơ sở xử lý, nơi lưu trữ và thời hạn lưu trước khi hoàn thiện chính sách.',
        ],
      },
      {
        title: 'Lựa chọn và quyền của người dùng',
        paragraphs: [
          'Quy trình truy cập, sửa, xóa dữ liệu, xóa tài khoản, liên hệ và xử lý yêu cầu cần được mô tả chính xác theo implementation hiện hành. Đầu mối liên hệ và thời hạn phản hồi chưa được chủ dự án xác nhận.',
        ],
      },
      {
        title: 'Thông tin cần xác nhận trước khi công bố',
        bullets: [
          'Danh mục dữ liệu, mục đích sử dụng và các bên nhận dữ liệu trong app/backend.',
          'Hosting website, access log, vị trí lưu trữ, quyền truy cập và thời hạn retention.',
          'Kênh liên hệ, quy trình yêu cầu quyền và ngày chính sách có hiệu lực.',
        ],
      },
    ],
  },
  'rights-and-responsibilities': {
    title: 'Quyền và nghĩa vụ',
    description: 'Bản nháp quyền, trách nhiệm và nguyên tắc an toàn của người dùng.',
    intro:
      'BẢN NHÁP — trang giải thích này không thay thế điều khoản sử dụng hoặc tư vấn pháp lý. Quy trình cụ thể cần được rà soát theo implementation trước khi công bố.',
    sections: [
      {
        title: 'Quyền của người dùng',
        bullets: [
          'Được biết rõ tính năng nào đang khả dụng và nội dung nào chỉ là kế hoạch.',
          'Được sử dụng nhiệm vụ an toàn, không bị yêu cầu thực hiện hành vi có nguy cơ gây hại hoặc trái pháp luật.',
          'Nguyên tắc sản phẩm cho phép người dùng xóa tài khoản; hướng dẫn và hệ quả lưu/xóa dữ liệu phải khớp với quy trình thực tế trước khi công bố.',
          'Được biết cách liên hệ hỗ trợ; kênh liên hệ hiện chưa được xác nhận.',
        ],
      },
      {
        title: 'Trách nhiệm dự kiến của người dùng',
        bullets: [
          'Chỉ thực hiện nhiệm vụ phù hợp với sức khỏe, hoàn cảnh và khả năng cá nhân; dừng lại khi cảm thấy không an toàn.',
          'Không sử dụng sản phẩm để quấy rối, gây hại, vi phạm pháp luật hoặc xâm phạm quyền của người khác.',
          'Bảo vệ thông tin đăng nhập và đọc nội dung điều khoản/chính sách đã được duyệt trước khi sử dụng.',
        ],
      },
      {
        title: 'Trách nhiệm của dự án',
        paragraphs: [
          'Dự án cần mô tả tính năng đúng trạng thái phát hành, giữ nhiệm vụ trong giới hạn an toàn, công bố thông tin quyền riêng tư chính xác và cung cấp đầu mối hỗ trợ trước khi public. Các cam kết cụ thể cần được chủ dự án duyệt.',
        ],
      },
    ],
  },
  faq: {
    title: 'Câu hỏi thường gặp',
    description: 'Thông tin dự kiến về Thức Tỉnh, an toàn, tuổi sử dụng và phát hành.',
    intro:
      'Các câu trả lời dưới đây là nội dung nháp theo phạm vi sản phẩm hiện được ghi nhận. Thông tin phát hành và liên hệ sẽ được bổ sung sau khi xác nhận.',
    sections: [],
    faqs: viFaqs,
  },
};

const enPages: LocaleCopy['pages'] = {
  about: {
    title: 'About the app',
    description: 'The product goal and real-life RPG loop behind Thức Tỉnh.',
    intro:
      'Thức Tỉnh is a planned app that turns real-life goals into small, trackable steps, inspired by the feeling of a “System” guiding the player.',
    sections: [
      {
        title: 'The core loop',
        paragraphs: [
          'Users receive personalized quests, record character progress through real-life activities, and gradually unlock story content.',
        ],
      },
      {
        title: 'Planned MVP scope',
        bullets: [
          'A survey/status flow and three attributes: STR, INT, and FIN.',
          'A planned catalog of 60–80 quests, XP, levels, and the first story chapter.',
          'Step counting and reminders to support daily routines.',
        ],
      },
      {
        title: 'Safety and original design',
        paragraphs: [
          'Quests must not encourage fasting, excessive exercise, sleep deprivation, dangerous activities, or illegal behavior. The “System” identity is original to this project and does not use characters or assets from existing works.',
          'Release status, version information, and store links have not been confirmed; they will appear only after owner approval.',
        ],
      },
    ],
  },
  terms: {
    title: 'Terms of use',
    description: 'Draft terms for Thức Tỉnh, pending project-owner review.',
    intro:
      'DRAFT — this text has not been approved for publication, has no effective date, and is not legal advice.',
    sections: [
      {
        title: 'Status and scope',
        paragraphs: [
          'This is an outline for the project owner to review against the actual implementation. The service provider, effective date, governing law, and support process have not been confirmed. Do not treat this draft as terms currently in force.',
        ],
      },
      {
        title: 'Intended audience',
        paragraphs: [
          'The product is intended for people aged 16 and older. The age-attestation flow and specific conditions of use must be checked against the app before publication.',
        ],
      },
      {
        title: 'Quests and safety',
        paragraphs: [
          'Product principles exclude quests involving fasting, excessive exercise, sleep deprivation, dangerous challenges, or illegal conduct. The final content and reporting process for unsuitable quests require owner approval.',
        ],
      },
      {
        title: 'Features and transactions',
        paragraphs: [
          'Guilds, rankings, payments, user-created quests, and runtime AI-generated quests are outside the documented MVP. Any “savings jar” feature is for recording only; the app does not hold money. This scope must be rechecked before each release.',
        ],
      },
      {
        title: 'Contact and changes',
        paragraphs: [
          'The support channel, operating entity, and change-notice process have not been finalized. The project owner must provide and approve these details before publishing the terms.',
        ],
      },
    ],
  },
  'privacy-policy': {
    title: 'Privacy policy',
    description: 'Draft privacy information for Thức Tỉnh, pending data and hosting review.',
    intro:
      'DRAFT — this is not a complete privacy policy. Do not publish it as a legal notice until app data flows and hosting configuration have been reviewed.',
    sections: [
      {
        title: 'Current website workspace',
        paragraphs: [
          'The current website source does not integrate accounts, Supabase, forms, analytics, advertising, or tracking cookies. Hosting has not been selected; access logs, retention, and provider details must be verified before release.',
        ],
      },
      {
        title: 'Mobile app',
        paragraphs: [
          'The planned MVP includes accounts, quest progress, step counting, and reminders. This describes product scope, not an audited data inventory. Actual app/backend flows, purposes, processing basis, storage locations, and retention periods must be checked before the policy is finalized.',
        ],
      },
      {
        title: 'User choices and rights',
        paragraphs: [
          'Access, correction, deletion, account deletion, contact, and request-handling procedures must accurately match the current implementation. A contact channel and response timeline have not been confirmed by the project owner.',
        ],
      },
      {
        title: 'Items to confirm before publication',
        bullets: [
          'Data categories, purposes, and recipients in the app/backend.',
          'Website hosting, access logs, storage region, access controls, and retention.',
          'Contact channel, rights-request process, and policy effective date.',
        ],
      },
    ],
  },
  'rights-and-responsibilities': {
    title: 'Rights and responsibilities',
    description: 'Draft user rights, responsibilities, and safety principles.',
    intro:
      'DRAFT — this explanatory page does not replace the terms of use or legal advice. Specific procedures must be reviewed against the implementation before publication.',
    sections: [
      {
        title: 'User rights',
        bullets: [
          'To know which features are available and which are only planned.',
          'To use quests that are safe and do not require harmful or unlawful behavior.',
          'Account deletion is a product principle; instructions and data-deletion consequences must match the real process before publication.',
          'To know how to contact support; a contact channel has not yet been confirmed.',
        ],
      },
      {
        title: 'Expected user responsibilities',
        bullets: [
          'Only attempt quests that fit your health, circumstances, and ability; stop if an activity feels unsafe.',
          'Do not use the product to harass, harm, break the law, or violate another person’s rights.',
          'Protect sign-in information and review approved terms and privacy information before using the product.',
        ],
      },
      {
        title: 'Project responsibilities',
        paragraphs: [
          'The project should describe features according to their release status, keep quests within safety limits, publish accurate privacy information, and provide a support contact before public release. Specific commitments require owner approval.',
        ],
      },
    ],
  },
  faq: {
    title: 'Frequently asked questions',
    description: 'Planned information about Thức Tỉnh, safety, age, and release status.',
    intro:
      'These answers are draft copy based on the currently documented product scope. Release information and contact details will be added after confirmation.',
    sections: [],
    faqs: enFaqs,
  },
};

const viHome: HomeCopy = {
  eyebrow: 'NHIỆM VỤ ĐỜI THỰC · TIẾN TRÌNH NHÂN VẬT · TRUYỆN',
  title: 'Mỗi ngày, tiến thêm một bước trong câu chuyện của bạn.',
  description:
    'Thức Tỉnh hướng tới việc biến mục tiêu đời thực thành nhiệm vụ RPG nhỏ, giúp bạn ghi nhận nỗ lực và mở dần hành trình của nhân vật.',
  primaryAction: 'Khám phá cách hoạt động',
  secondaryAction: 'Đọc câu hỏi thường gặp',
  systemLabel: 'HỆ THỐNG THỨC TỈNH',
  systemStatus: 'ĐANG CHỜ BẠN',
  systemMessage: 'Một nhiệm vụ nhỏ cũng có thể bắt đầu thay đổi lớn.',
  systemHint: 'MVP dự kiến · nội dung đang được hoàn thiện',
  processEyebrow: 'VÒNG LẶP CỐT LÕI',
  processTitle: 'Tiến bộ ngoài đời. Mở khóa trong game.',
  processDescription:
    'Một vòng lặp rõ ràng kết nối hành động hằng ngày với cảm giác tiến triển trong game.',
  steps: [
    {
      number: '01',
      title: 'Nhận nhiệm vụ',
      description: 'Bắt đầu từ những mục tiêu đời thực được chia thành bước nhỏ, dễ hiểu.',
    },
    {
      number: '02',
      title: 'Ghi nhận tiến trình',
      description: 'Hoàn thành hoạt động để tích lũy XP và phát triển nhân vật theo thời gian.',
    },
    {
      number: '03',
      title: 'Mở chương truyện',
      description: 'Tiến trình tạo động lực để bạn tiếp tục hành trình và khám phá câu chuyện.',
    },
  ],
  statsEyebrow: 'HỒ SƠ NHÂN VẬT',
  statsTitle: 'Ba hướng phát triển, một hành trình của riêng bạn.',
  stats: [
    { code: 'STR', label: 'Thể lực', description: 'Chăm sóc vận động và sức bền.' },
    { code: 'INT', label: 'Trí tuệ', description: 'Nuôi dưỡng học hỏi và tư duy.' },
    { code: 'FIN', label: 'Tài chính', description: 'Ghi nhận thói quen tài chính lành mạnh.' },
  ],
  featuresEyebrow: 'MVP DỰ KIẾN',
  featuresTitle: 'Một khởi đầu vừa đủ để tạo đà.',
  featuresDescription:
    'Phạm vi ban đầu tập trung vào thói quen cá nhân, tiến trình dễ hiểu và chương truyện đầu tiên.',
  features: [
    {
      title: 'Nhiệm vụ phù hợp',
      description: 'Khảo sát và status làm nền cho trải nghiệm nhiệm vụ theo từng người.',
    },
    {
      title: 'Tiến trình nhìn thấy được',
      description: 'XP, cấp độ và ba chỉ số phản hồi nỗ lực qua từng chặng.',
    },
    {
      title: 'Nhịp sống bền vững',
      description: 'Đếm bước và nhắc việc hỗ trợ bạn giữ nhịp mà không cần thử thách cực đoan.',
    },
  ],
  audienceTitle: 'Dành cho người dùng từ 16 tuổi.',
  audienceDescription:
    'Nhiệm vụ được định hướng an toàn: không nhịn ăn, tập quá sức, mất ngủ, mạo hiểm hay vi phạm pháp luật. Thức Tỉnh không giữ tiền; mọi nội dung tài chính chỉ là ghi nhận.',
  faqEyebrow: 'CẦN BIẾT THÊM?',
  faqTitle: 'Một vài câu trả lời trước khi bắt đầu.',
  faqLink: 'Xem tất cả câu hỏi',
  faqs: viFaqs.slice(0, 3),
};

const enHome: HomeCopy = {
  eyebrow: 'REAL-LIFE QUESTS · CHARACTER PROGRESS · STORY',
  title: 'Take one step forward in your story, every day.',
  description:
    'Thức Tỉnh is planned to turn real-life goals into small RPG-style quests, helping you track your effort and gradually unlock your character’s journey.',
  primaryAction: 'Explore how it works',
  secondaryAction: 'Read frequently asked questions',
  systemLabel: 'THỨC TỈNH SYSTEM',
  systemStatus: 'AWAITING YOU',
  systemMessage: 'A small quest can be the start of a meaningful change.',
  systemHint: 'Planned MVP · content in progress',
  processEyebrow: 'THE CORE LOOP',
  processTitle: 'Make progress in life. Unlock it in-game.',
  processDescription:
    'A clear loop connects everyday action with a sense of progress in the game.',
  steps: [
    {
      number: '01',
      title: 'Receive a quest',
      description: 'Start with real-life goals broken into small, understandable steps.',
    },
    {
      number: '02',
      title: 'Record progress',
      description: 'Complete an activity to earn XP and develop your character over time.',
    },
    {
      number: '03',
      title: 'Unlock a story chapter',
      description: 'Progress gives you a reason to continue the journey and discover the story.',
    },
  ],
  statsEyebrow: 'CHARACTER PROFILE',
  statsTitle: 'Three paths of growth. One journey of your own.',
  stats: [
    { code: 'STR', label: 'Strength', description: 'Care for movement and endurance.' },
    { code: 'INT', label: 'Insight', description: 'Nurture learning and clear thinking.' },
    { code: 'FIN', label: 'Finance', description: 'Track healthy financial habits.' },
  ],
  featuresEyebrow: 'PLANNED MVP',
  featuresTitle: 'A focused start that helps build momentum.',
  featuresDescription:
    'The initial scope focuses on personal habits, understandable progress, and the first story chapter.',
  features: [
    {
      title: 'Personalized quests',
      description: 'A survey and status flow form the foundation for quests tailored to each person.',
    },
    {
      title: 'Progress you can see',
      description: 'XP, levels, and three attributes reflect effort along the way.',
    },
    {
      title: 'A sustainable rhythm',
      description: 'Step counting and reminders help maintain a routine without extreme challenges.',
    },
  ],
  audienceTitle: 'For people aged 16 and older.',
  audienceDescription:
    'Quests are intended to be safe: no fasting, excessive exercise, sleep deprivation, dangerous activities, or illegal behavior. Thức Tỉnh does not hold money; financial content is for tracking only.',
  faqEyebrow: 'GOOD TO KNOW',
  faqTitle: 'A few answers before you begin.',
  faqLink: 'See all questions',
  faqs: enFaqs.slice(0, 3),
};

export const copy: Record<Locale, LocaleCopy> = {
  vi: {
    languageName: 'Tiếng Việt',
    previewNotice: 'Bản xem trước — nội dung cần được duyệt trước khi công bố.',
    brandTagline: 'NHIỆM VỤ ĐỜI THỰC · TIẾN TRÌNH RPG',
    navigation: {
      about: 'Thông tin',
      terms: 'Điều khoản',
      'privacy-policy': 'Quyền riêng tư',
      'rights-and-responsibilities': 'Quyền & nghĩa vụ',
      faq: 'FAQ',
    },
    footerDescription: 'Một hành trình nhỏ cho những thay đổi ngoài đời thực.',
    footerLegal: 'Nội dung website đang ở giai đoạn xem trước.',
    home: viHome,
    pages: viPages,
    notFound: {
      title: 'Không tìm thấy trang',
      description: 'Đường dẫn này không tồn tại hoặc đã được thay đổi.',
      homeAction: 'Về trang chủ',
    },
  },
  en: {
    languageName: 'English',
    previewNotice: 'Preview — content requires review before publication.',
    brandTagline: 'REAL-LIFE QUESTS · RPG PROGRESS',
    navigation: {
      about: 'About',
      terms: 'Terms',
      'privacy-policy': 'Privacy',
      'rights-and-responsibilities': 'Rights & responsibilities',
      faq: 'FAQ',
    },
    footerDescription: 'A small journey for real-life change.',
    footerLegal: 'Website content is in preview.',
    home: enHome,
    pages: enPages,
    notFound: {
      title: 'Page not found',
      description: 'This address does not exist or may have changed.',
      homeAction: 'Return home',
    },
  },
};