//
//  ViewController.swift
//  quote-app
//
//  Created by Anchal Rawat on 25/02/26.
//

import UIKit

final class ViewController: UIViewController {

    // MARK: - UI
    private let gradientLayer = CAGradientLayer()
    private let card = QuoteCardView()
    private let hintLabel: UILabel = {
        let label = UILabel()
        label.text = "Swipe left/right to browse"
        label.font = UIFont.preferredFont(forTextStyle: .footnote)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private let spinner: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .medium)
        v.hidesWhenStopped = true
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // MARK: - Stores
    private let quoteStore = QuoteStore()
    private let likesStore = LikesStore()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Quotes"
        setupBackground()
        setupLayout()
        setupGestures()
        setupNavigation()
        card.likeButton.addTarget(self, action: #selector(toggleLike), for: .touchUpInside)
        spinner.startAnimating()
        updateUI(animated: false)
        Task { [weak self] in
            await self?.quoteStore.loadInitial()
            self?.spinner.stopAnimating()
            self?.updateUI(animated: false)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    // MARK: - Setup
    private func setupBackground() {
        gradientLayer.colors = [
            UIColor.systemBackground.cgColor,
            UIColor.systemTeal.withAlphaComponent(0.15).cgColor
        ]
        gradientLayer.locations = [0, 1]
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    private func setupLayout() {
        view.addSubview(card)
        view.addSubview(hintLabel)
        view.addSubview(spinner)
        card.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 220),

            hintLabel.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 16),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            spinner.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 8),
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupNavigation() {
        let likesItem = UIBarButtonItem(title: "Likes", style: .plain, target: self, action: #selector(openLikes))
        navigationItem.rightBarButtonItem = likesItem
    }

    private func setupGestures() {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        view.addGestureRecognizer(pan)
    }

    // MARK: - Actions
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: view)
        switch gesture.state {
        case .began, .changed:
            let width = max(1, view.bounds.width)
            let progress = min(1, max(-1, translation.x / (width / 2)))
            let rotation = progress * (.pi / 24) // ~7.5 degrees
            let scale = 1 - min(0.06, abs(progress) * 0.06)
            let transform = CGAffineTransform(translationX: translation.x, y: translation.y * 0.1)
                .rotated(by: rotation)
                .scaledBy(x: scale, y: scale)
            card.transform = transform
            card.alpha = 1 - min(0.2, abs(progress) * 0.2)
        case .ended, .cancelled:
            let velocity = gesture.velocity(in: view)
            let shouldSwipe = abs(translation.x) > view.bounds.width * 0.25 || abs(velocity.x) > 600
            if shouldSwipe {
                let direction = translation.x < 0 ? 1 : -1 // left -> next, right -> previous
                completeSwipe(direction: direction, initialVelocity: velocity.x)
            } else {
                cancelSwipe()
            }
        default:
            break
        }
    }

    private func completeSwipe(direction: Int, initialVelocity: CGFloat) {
        view.isUserInteractionEnabled = false
        let offX: CGFloat = direction == 1 ? -(view.bounds.width + 60) : (view.bounds.width + 60)
        // Animate card off-screen in the swipe direction
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn], animations: {
            let rotate: CGFloat = direction == 1 ? -0.15 : 0.15
            self.card.transform = self.card.transform.translatedBy(x: offX, y: 0).rotated(by: rotate)
            self.card.alpha = 0.0
        }, completion: { _ in
            Task { [weak self] in
                guard let self = self else { return }
                await self.quoteStore.advance(direction: direction)
                // Update content without animation, then bring the card back from the opposite side
                self.updateUI(animated: false)
                let startX: CGFloat = direction == 1 ? (self.view.bounds.width + 60) : -(self.view.bounds.width + 60)
                self.card.transform = CGAffineTransform(translationX: startX, y: 0).scaledBy(x: 0.98, y: 0.98)
                self.card.alpha = 0.0
                UIView.animate(withDuration: 0.28, delay: 0, usingSpringWithDamping: 0.86, initialSpringVelocity: 0.5, options: [.curveEaseOut], animations: {
                    self.card.transform = .identity
                    self.card.alpha = 1.0
                }, completion: { _ in
                    self.view.isUserInteractionEnabled = true
                })
            }
        })
    }

    private func cancelSwipe() {
        UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 0.9, initialSpringVelocity: 0.6, options: [.curveEaseOut], animations: {
            self.card.transform = .identity
            self.card.alpha = 1.0
        })
    }

    @objc private func toggleLike() {
        guard let quote = quoteStore.currentQuote() else { return }
        likesStore.toggleLike(quote)
        updateLikeButton()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    @objc private func openLikes() {
        let vc = LikesViewController(likesStore: likesStore)
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }

    // MARK: - UI Updates
    private func updateUI(animated: Bool) {
        guard let quote = quoteStore.currentQuote() else {
            card.isHidden = false
            card.isUserInteractionEnabled = false
            let message = spinner.isAnimating ? "Fetching quotes…" : "No quotes available"
            let subtitle = spinner.isAnimating ? "Please wait" : "Check your internet connection"
            card.updatePlaceholder(message: message, subtitle: subtitle)
            card.alpha = 1.0
            return
        }
        card.isUserInteractionEnabled = true
        card.update(quote: quote)
        updateLikeButton()
        if animated { animateCardIn() }
    }

    private func updateLikeButton() {
        guard let quote = quoteStore.currentQuote() else { return }
        let isLiked = likesStore.isLiked(quote)
        card.setLiked(isLiked)
    }

    private func animateCardOff(direction: Int) {
        let offX: CGFloat = direction > 0 ? -(view.bounds.width + 60) : (view.bounds.width + 60)
        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseIn], animations: {
            let rotate: CGFloat = direction > 0 ? -0.15 : 0.15
            self.card.transform = CGAffineTransform(translationX: offX, y: 0).rotated(by: rotate).scaledBy(x: 0.96, y: 0.96)
            self.card.alpha = 0.0
        })
    }
    private func animateCardIn() {
        self.card.transform = CGAffineTransform(translationX: 0, y: 24).scaledBy(x: 0.98, y: 0.98)
        self.card.alpha = 0.0
        UIView.animate(withDuration: 0.28, delay: 0, usingSpringWithDamping: 0.86, initialSpringVelocity: 0.4, options: [.curveEaseOut]) {
            self.card.transform = .identity
            self.card.alpha = 1.0
        }
    }
}

