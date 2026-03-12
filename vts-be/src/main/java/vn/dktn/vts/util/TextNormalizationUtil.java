package vn.dktn.vts.util;

import java.text.Normalizer;
import java.util.regex.Pattern;

/**
 * Utility class for text normalization, especially for Vietnamese text
 * Helps with search functionality by removing diacritical marks
 */
public class TextNormalizationUtil {

    private static final Pattern DIACRITICS_PATTERN = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");

    /**
     * Normalize Vietnamese text by removing diacritical marks (accents)
     * Examples:
     * - "Thái Nguyên" -> "thai nguyen"
     * - "Đà Nẵng" -> "da nang"
     * - "Hà Nội" -> "ha noi"
     * 
     * @param text the text to normalize
     * @return normalized text in lowercase without accents, or empty string if input is null
     */
    public static String normalize(String text) {
        if (text == null || text.trim().isEmpty()) {
            return "";
        }
        
        // Convert to lowercase first
        String lowercaseText = text.toLowerCase().trim();
        
        // Handle special Vietnamese characters that don't normalize properly with NFD
        lowercaseText = lowercaseText
            .replace("đ", "d")
            .replace("Đ", "d");
        
        // Normalize using NFD (Canonical Decomposition) to separate base characters from diacritics
        String normalized = Normalizer.normalize(lowercaseText, Normalizer.Form.NFD);
        
        // Remove all diacritical marks
        normalized = DIACRITICS_PATTERN.matcher(normalized).replaceAll("");
        
        return normalized;
    }

    /**
     * Check if search term matches target text with diacritical mark handling
     * Both search term and target text are normalized before comparison
     * 
     * @param searchTerm the search term (may or may not have accents)
     * @param targetText the target text to search in (may or may not have accents)
     * @return true if normalized search term is contained in normalized target text
     */
    public static boolean containsIgnoreAccents(String searchTerm, String targetText) {
        if (searchTerm == null || targetText == null) {
            return false;
        }
        
        String normalizedSearchTerm = normalize(searchTerm);
        String normalizedTargetText = normalize(targetText);
        
        return normalizedTargetText.contains(normalizedSearchTerm);
    }

    /**
     * Check if two texts are equal ignoring diacritical marks
     * 
     * @param text1 first text
     * @param text2 second text
     * @return true if both texts are equal after normalization
     */
    public static boolean equalsIgnoreAccents(String text1, String text2) {
        if (text1 == null && text2 == null) {
            return true;
        }
        if (text1 == null || text2 == null) {
            return false;
        }
        
        return normalize(text1).equals(normalize(text2));
    }
}
