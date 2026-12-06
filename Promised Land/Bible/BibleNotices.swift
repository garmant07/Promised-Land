import Foundation

/// Publisher notices are centralized so chapter footers and About always agree.
nonisolated enum BibleNotices {
    static func notice(for translation: BibleTranslation) -> String {
        switch translation {
        case .asv: return "ASV · Public domain"
        case .kjv: return "KJV · Public domain"
        case .bsb: return "BSB · Public domain"
        case .esv: return "Scripture quotations are from the ESV® Bible (The Holy Bible, English Standard Version®), © 2001 by Crossway, a publishing ministry of Good News Publishers. Used by permission. All rights reserved. The ESV text may not be quoted in any publication made available to the public by a Creative Commons license. The ESV may not be translated into any other language.\n\nUsers may not copy or download more than 500 verses of the ESV Bible or more than one half of any book of the ESV Bible."
        case .niv: return "The Holy Bible, New International Version® NIV® Copyright © 1973, 1978, 1984, 2011 by Biblica, Inc.® Used by Permission of Biblica, Inc.® All rights reserved worldwide."
        case .nlt: return "Holy Bible, New Living Translation, copyright © 1996, 2004, 2015 by Tyndale House Foundation. All rights reserved. Used by permission of Tyndale House Publishers, Carol Stream, Illinois 60188. All rights reserved."
        case .csb: return "Scripture quotations marked CSB have been taken from the Christian Standard Bible®, Copyright © 2017 by Holman Bible Publishers. Used by permission. Christian Standard Bible® and CSB® are federally registered trademarks of Holman Bible Publishers."
        default: return ""
        }
    }

    static func publisher(for translation: BibleTranslation) -> String {
        switch translation {
        case .esv: "Crossway"
        case .niv: "Biblica"
        case .nlt: "Tyndale"
        case .csb: "Holman"
        default: "Public domain"
        }
    }
}
