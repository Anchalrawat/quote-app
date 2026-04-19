import UIKit

final class QuoteCardView: UIView {
    // MARK: - Subviews
    private let quoteMarkLabel: UILabel = {
        let label = UILabel()
        label.text = "“"
        label.font = UIFont.systemFont(ofSize: 48, weight: .bold)
        label.textColor = .tertiaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let quoteLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = UIFont.preferredFont(forTextStyle: .title2)
        label.adjustsFontForContentSizeCategory = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let authorLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.textAlignment = .center
        label.font = UIFont.italicSystemFont(ofSize: UIFont.preferredFont(forTextStyle: .headline).pointSize)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    let likeButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
        let button = UIButton(configuration: config)
        button.tintColor = .systemPink
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.12
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 8)

        let content = UIStackView(arrangedSubviews: [quoteMarkLabel, quoteLabel, authorLabel])
        content.axis = .vertical
        content.alignment = .fill
        content.spacing = 12
        content.translatesAutoresizingMaskIntoConstraints = false

        addSubview(content)
        addSubview(likeButton)

        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            content.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),

            likeButton.topAnchor.constraint(greaterThanOrEqualTo: content.bottomAnchor, constant: 12),
            likeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            likeButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])

        // Initial like button appearance
        setLiked(false)
    }

    // MARK: - Public API
    func update(quote: Quote) {
        quoteMarkLabel.isHidden = false
        quoteLabel.text = quote.content
        authorLabel.text = "— \(quote.author)"
    }

    func setLiked(_ liked: Bool) {
        let symbolName = liked ? "heart.fill" : "heart"
        let image = UIImage(systemName: symbolName)
        likeButton.setImage(image, for: .normal)
        likeButton.accessibilityLabel = liked ? "Unlike" : "Like"
    }

    func updatePlaceholder(message: String, subtitle: String?) {
        quoteMarkLabel.isHidden = true
        quoteLabel.text = message
        authorLabel.text = subtitle
    }
}
