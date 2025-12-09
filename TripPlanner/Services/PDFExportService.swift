//
//  PDFExportService.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import PDFKit
import UIKit

class PDFExportService {
    static let shared = PDFExportService()

    private init() {}

    func generateItineraryPDF(for trip: Trip) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "TripPlanner",
            kCGPDFContextAuthor: "Diana Maldonado",
            kCGPDFContextTitle: trip.name
        ]

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]

        let pageWidth: CGFloat = 612 // Letter size
        let pageHeight: CGFloat = 792
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(trip.name)_Itinerary.pdf")

        do {
            try renderer.writePDF(to: tempURL) { context in
                context.beginPage()

                var yPosition: CGFloat = 60

                // Title
                let titleAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 28),
                    .foregroundColor: UIColor.systemBlue
                ]
                let title = trip.name
                title.draw(at: CGPoint(x: 60, y: yPosition), withAttributes: titleAttributes)
                yPosition += 40

                // Destination
                let destAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 20),
                    .foregroundColor: UIColor.darkGray
                ]
                trip.destination.draw(at: CGPoint(x: 60, y: yPosition), withAttributes: destAttributes)
                yPosition += 35

                // Dates
                let dateFormatter = DateFormatter()
                dateFormatter.dateStyle = .medium
                let dateText = "\(dateFormatter.string(from: trip.startDate)) - \(dateFormatter.string(from: trip.endDate))"
                let dateAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .foregroundColor: UIColor.gray
                ]
                dateText.draw(at: CGPoint(x: 60, y: yPosition), withAttributes: dateAttributes)
                yPosition += 30

                // Divider
                let dividerPath = UIBezierPath()
                dividerPath.move(to: CGPoint(x: 60, y: yPosition))
                dividerPath.addLine(to: CGPoint(x: pageWidth - 60, y: yPosition))
                UIColor.lightGray.setStroke()
                dividerPath.lineWidth = 1
                dividerPath.stroke()
                yPosition += 25

                // Budget Summary
                let budgetAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 16),
                    .foregroundColor: UIColor.black
                ]
                "Budget".draw(at: CGPoint(x: 60, y: yPosition), withAttributes: budgetAttributes)
                yPosition += 25

                let budgetTextAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .foregroundColor: UIColor.darkGray
                ]
                let budgetText = String(format: "Total: $%.2f | Spent: $%.2f | Remaining: $%.2f",
                                       trip.totalBudget, trip.spentBudget, trip.remainingBudget)
                budgetText.draw(at: CGPoint(x: 60, y: yPosition), withAttributes: budgetTextAttributes)
                yPosition += 40

                // Days and Activities
                let dayTitleAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 18),
                    .foregroundColor: UIColor.systemBlue
                ]

                let activityAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .foregroundColor: UIColor.black
                ]

                let timeAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.gray
                ]

                for (index, day) in trip.days.enumerated() {
                    // Check if we need a new page
                    if yPosition > pageHeight - 150 {
                        context.beginPage()
                        yPosition = 60
                    }

                    // Day header
                    let dayTitle = "Day \(index + 1): \(day.dayNumber)"
                    dayTitle.draw(at: CGPoint(x: 60, y: yPosition), withAttributes: dayTitleAttributes)
                    yPosition += 30

                    // Activities
                    for activity in day.activities.sorted(by: { $0.startTime < $1.startTime }) {
                        if yPosition > pageHeight - 100 {
                            context.beginPage()
                            yPosition = 60
                        }

                        // Activity time
                        activity.timeRange.draw(at: CGPoint(x: 80, y: yPosition), withAttributes: timeAttributes)
                        yPosition += 20

                        // Activity name and category
                        let activityText = "\(activity.category.rawValue) - \(activity.name)"
                        activityText.draw(at: CGPoint(x: 80, y: yPosition), withAttributes: activityAttributes)
                        yPosition += 20

                        // Location if available
                        if !activity.location.isEmpty {
                            let locationText = "📍 \(activity.location)"
                            locationText.draw(at: CGPoint(x: 80, y: yPosition), withAttributes: timeAttributes)
                            yPosition += 18
                        }

                        // Cost if available
                        if activity.cost > 0 {
                            let costText = String(format: "💰 $%.2f", activity.cost)
                            costText.draw(at: CGPoint(x: 80, y: yPosition), withAttributes: timeAttributes)
                            yPosition += 18
                        }

                        yPosition += 10
                    }

                    yPosition += 15
                }

                // Footer
                let footerAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.lightGray
                ]
                let footer = "Generated by TripPlanner - \(Date().formatted())"
                footer.draw(at: CGPoint(x: 60, y: pageHeight - 40), withAttributes: footerAttributes)
            }

            return tempURL
        } catch {
            print("Error generating PDF: \(error)")
            return nil
        }
    }

    func sharePDF(url: URL) -> UIActivityViewController {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        return activityVC
    }
}
