// AI Comprehensive Nutrient Tracking System - Frontend Logic

// API base URL (would be configured based on deployment)
const API_BASE_URL = '/api/v1';

// Mock data for demonstration (would be replaced with actual API calls)
let mockUserId = '00000000-0000-0000-0000-000000000001';
let mockFoodEntries = [];
let mockNutrients = {
    calories: 0,
    protein_g: 0,
    carbohydrates_g: 0,
    fat_g: 0,
    fiber_g: 0,
    sugar_g: 0
};

// DOM Elements
const foodForm = document.getElementById('foodForm');
const foodInput = document.getElementById('foodInput');
const mealTimeInput = document.getElementById('mealTime');
const formResult = document.getElementById('formResult');
const caloriesValue = document.getElementById('caloriesValue');
const proteinValue = document.getElementById('proteinValue');
const carbsValue = document.getElementById('carbsValue');
const fatValue = document.getElementById('fatValue');
const fiberValue = document.getElementById('fiberValue');
const sugarValue = document.getElementById('sugarValue');
const insightsList = document.getElementById('insightsList');
const recentEntries = document.getElementById('recentEntries');

// Initialize the UI when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    console.log('DOMContentLoaded fired - initializing UI');
    
    // Function to set meal time to now
    function setMealTimeNow() {
        const now = new Date();
        const datetimeString = now.toISOString().slice(0, 16);
        console.log('Setting meal time to:', datetimeString);
        mealTimeInput.value = datetimeString;
        console.log('Actual value set:', mealTimeInput.value);
        return datetimeString;
    }
    
    // Set initial value
    setMealTimeNow();
    
    // Also set after a small delay to ensure it sticks
    setTimeout(setMealTimeNow, 100);
    
    // Load initial data
    loadTodayNutrients();
    loadInsights();
    loadRecentEntries();
    
    // Set up form submission
    foodForm.addEventListener('submit', handleFoodSubmit);
});

// Handle food form submission
async function handleFoodSubmit(e) {
    e.preventDefault();
    
    const rawInput = foodInput.value.trim();
    const consumedAt = mealTimeInput.value;
    
    if (!rawInput) {
        showFormResult('Please enter what you ate', 'error');
        return;
    }
    
    // Show loading state
    showFormResult('Logging your meal...', 'loading');
    foodForm.disabled = true;
    
    try {
        // In a real implementation, this would be:
        // const response = await fetch(`${API_BASE_URL}/food-entries`, {
        //     method: 'POST',
        //     headers: { 'Content-Type': 'application/json' },
        //     body: JSON.stringify({ raw_input: rawInput, consumed_at: consumedAt })
        // });
        // 
        // if (!response.ok) throw new Error('Failed to log food');
        // const result = await response.json();
        
        // For now, simulate with mock data
        await simulateFoodLogging(rawInput, consumedAt);
        
        // Clear form and show success
        foodInput.value = '';
        showFormResult('Meal logged successfully!', 'success');
        
        // Reload data
        loadTodayNutrients();
        loadInsights();
        loadRecentEntries();
        
    } catch (error) {
        console.error('Error logging food:', error);
        showFormResult('Failed to log meal. Please try again.', 'error');
    } finally {
        foodForm.disabled = false;
    }
}

// Simulate food logging (replace with actual API call)
function simulateFoodLogging(rawInput, consumedAt) {
    return new Promise((resolve) => {
        setTimeout(() => {
            // Parse the input (simplified)
            const parsedItems = parseFoodInput(rawInput);
            
            // Create mock entry
            const entry = {
                id: generateId(),
                raw_input: rawInput,
                parsed_items: parsedItems,
                consumed_at: consumedAt || new Date().toISOString(),
                logged_at: new Date().toISOString(),
                nutrients: calculateMockNutrients(parsedItems)
            };
            
            mockFoodEntries.unshift(entry);
            
            // Update mock nutrients (simplified)
            mockNutrients.calories += entry.nutrients.calories || 0;
            mockNutrients.protein_g += entry.nutrients.protein_g || 0;
            mockNutrients.carbohydrates_g += entry.nutrients.carbohydrates_g || 0;
            mockNutrients.fat_g += entry.nutrients.fat_g || 0;
            mockNutrients.fiber_g += entry.nutrients.fiber_g || 0;
            mockNutrients.sugar_g += entry.nutrients.sugar_g || 0;
            
            resolve();
        }, 1000); // Simulate network delay
    });
}

// Parse food input (simplified version - would use food_parser.py backend)
function parseFoodInput(text) {
    const items = [];
    const textLower = text.toLowerCase();
    
    // Simple food detection (in reality, this would use the food parser)
    const foodMap = {
        'egg': { food: 'egg', quantity: 2, unit: 'count' },
        'eggs': { food: 'egg', quantity: 2, unit: 'count' },
        'apple': { food: 'apple', quantity: 1, unit: 'count' },
        'banana': { food: 'banana', quantity: 1, unit: 'count' },
        'toast': { food: 'bread', quantity: 2, unit: 'slices' },
        'bread': { food: 'bread', quantity: 2, unit: 'slices' },
        'chicken': { food: 'chicken breast', quantity: 1, unit: 'piece' },
        'rice': { food: 'white rice', quantity: 1, unit: 'cup' },
        'milk': { food: 'milk', quantity: 1, unit: 'cup' }
    };
    
    // Split by common separators
    const parts = textLower.split(/\s+(and|with|\+|&)\s*|\s*,\s*/i);
    
    parts.forEach(part => {
        const cleanPart = part.trim();
        if (cleanPart && !['and', 'with', '+', '&'].includes(cleanPart)) {
            // Check if any food matches
            let matched = false;
            for (const [key, value] of Object.entries(foodMap)) {
                if (cleanPart.includes(key)) {
                    items.push({
                        food_name: value.food,
                        quantity: value.quantity,
                        unit_type: 'count',
                        unit_description: value.unit,
                        preparation: null,
                        confidence: 0.8,
                        raw_text: cleanPart
                    });
                    matched = true;
                    break;
                }
            }
            
            // If no match, add as unknown
            if (!matched) {
                items.push({
                    food_name: cleanPart,
                    quantity: 1,
                    unit_type: 'count',
                    unit_description: 'serving',
                    preparation: null,
                    confidence: 0.5,
                    raw_text: cleanPart
                });
            }
        }
    });
    
    return items;
}

// Calculate mock nutrients (simplified)
function calculateMockNutrients(parsedItems) {
    const nutrients = {
        calories: 0,
        protein_g: 0,
        carbohydrates_g: 0,
        fat_g: 0,
        fiber_g: 0,
        sugar_g: 0
    };
    
    // Mock nutrient values per item (simplified)
    const foodNutrients = {
        'egg': { calories: 155, protein_g: 13, fat_g: 11, carbohydrates_g: 1.1, fiber_g: 0, sugar_g: 1.1 },
        'apple': { calories: 95, protein_g: 0.5, carbohydrates_g: 25, fat_g: 0.3, fiber_g: 4.4, sugar_g: 19 },
        'banana': { calories: 105, protein_g: 1.3, carbohydrates_g: 27, fat_g: 0.4, fiber_g: 3.1, sugar_g: 14 },
        'bread': { calories: 130, protein_g: 4, carbohydrates_g: 23, fat_g: 1.5, fiber_g: 1.5, sugar_g: 3 },
        'chicken breast': { calories: 165, protein_g: 31, fat_g: 3.6, carbohydrates_g: 0, fiber_g: 0, sugar_g: 0 },
        'white rice': { calories: 205, protein_g: 4.2, carbohydrates_g: 45, fat_g: 0.4, fiber_g: 0.6, sugar_g: 0.1 },
        'milk': { calories: 122, protein_g: 8, carbohydrates_g: 12, fat_g: 4.8, fiber_g: 0, sugar_g: 12 }
    };
    
    parsedItems.forEach(item => {
        const foodKey = item.food_name.toLowerCase();
        const foodData = foodNutrients[foodKey] || { calories: 50, protein_g: 2, carbohydrates_g: 5, fat_g: 1, fiber_g: 1, sugar_g: 2 };
        
        // Simple quantity adjustment (in reality, would use unit conversion)
        const quantity = item.quantity;
        
        nutrients.calories += foodData.calories * quantity;
        nutrients.protein_g += foodData.protein_g * quantity;
        nutrients.carbohydrates_g += foodData.carbohydrates_g * quantity;
        nutrients.fat_g += foodData.fat_g * quantity;
        nutrients.fiber_g += foodData.fiber_g * quantity;
        nutrients.sugar_g += foodData.sugar_g * quantity;
    });
    
    return nutrients;
}

// Load today's nutrients
async function loadTodayNutrients() {
    try {
        // In real implementation:
        // const response = await fetch(`${API_BASE_URL}/nutrients/today`);
        // const nutrients = await response.json();
        
        // Use mock data for now
        caloriesValue.textContent = Math.round(mockNutrients.calories);
        proteinValue.textContent = mockNutrients.protein_g.toFixed(1);
        carbsValue.textContent = Math.round(mockNutrients.carbohydrates_g);
        fatValue.textContent = mockNutrients.fat_g.toFixed(1);
        fiberValue.textContent = mockNutrients.fiber_g.toFixed(1);
        sugarValue.textContent = Math.round(mockNutrients.sugar_g);
        
    } catch (error) {
        console.error('Error loading nutrients:', error);
        // Show zeros or error state
    }
}

// Load insights
async function loadInsights() {
    try {
        // In real implementation:
        // const response = await fetch(`${API_BASE_URL}/insights/summary`);
        // const insights = await response.json();
        
        // Generate mock insights
        const insights = generateMockInsights();
        
        insightsList.innerHTML = '';
        insights.forEach(insight => {
            const insightElement = document.createElement('div');
            insightElement.className = `insight-item ${insight.type}`;
            insightElement.innerHTML = `
                <div class="insight-icon">${getInsightIcon(insight.type)}</div>
                <div class="insight-content">
                    <h4>${insight.title}</h4>
                    <p>${insight.message}</p>
                    ${insight.recommendation ? `<small>${insight.recommendation}</small>` : ''}
                </div>
            `;
            insightsList.appendChild(insightElement);
        });
        
    } catch (error) {
        console.error('Error loading insights:', error);
    }
}

// Load recent entries
async function loadRecentEntries() {
    try {
        // In real implementation:
        // const response = await fetch(`${API_BASE_URL}/food-entries?limit=5`);
        // const entries = await response.json();
        
        // Use mock data
        recentEntries.innerHTML = '';
        
        const entriesToShow = mockFoodEntries.slice(0, 5);
        if (entriesToShow.length === 0) {
            recentEntries.innerHTML = '<p class="empty-state">No entries yet. Start by logging your first meal!</p>';
            return;
        }
        
        entriesToShow.forEach(entry => {
            const entryElement = document.createElement('div');
            entryElement.className = 'entry-item';
            
            const time = new Date(entry.consumed_at);
            const timeString = time.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
            
            const nutrientsHtml = Object.entries(entry.nutrients)
                .filter(([key, value]) => ['calories', 'protein_g', 'carbohydrates_g', 'fat_g'].includes(key) && value > 0)
                .map(([key, value]) => {
                    const label = key === 'calories' ? 'Cal' : key === 'protein_g' ? 'Pro' : key === 'carbohydrates_g' ? 'Carb' : 'Fat';
                    return `<div class="entry-nutrient"><div class="entry-nutrient-label">${label}</div><div class="entry-nutrient-value">${Math.round(value)}</div></div>`;
                })
                .join('');
            
            entryElement.innerHTML = `
                <div class="entry-text">
                    <strong>${entry.raw_input}</strong>
                    <div class="entry-time">${timeString}</div>
                </div>
                <div class="entry-nutrients">
                    ${nutrientsHtml}
                </div>
            `;
            
            recentEntries.appendChild(entryElement);
        });
        
    } catch (error) {
        console.error('Error loading recent entries:', error);
    }
}

// Helper functions
function showFormResult(message, type) {
    formResult.textContent = message;
    formResult.className = `result-message ${type}`;
    formResult.style.display = 'block';
    
    // Hide after 3 seconds
    setTimeout(() => {
        formResult.style.display = 'none';
    }, 3000);
}

function generateId() {
    return Math.random().toString(36).substr(2, 9);
}

function generateMockInsights() {
    const insights = [];
    
    // Generate insights based on mock nutrient data
    if (mockNutrients.protein_g < 50) {
        insights.push({
            type: 'info',
            title: 'Low Protein Intake',
            message: `Your protein intake is ${mockNutrients.protein_g.toFixed(1)}g today. Consider adding more protein-rich foods like eggs, chicken, or legumes.`,
            recommendation: 'Try adding a protein source to each meal'
        });
    } else if (mockNutrients.protein_g > 100) {
        insights.push({
            type: 'info',
            title: 'High Protein Intake',
            message: `You're getting plenty of protein today (${mockNutrients.protein_g.toFixed(1)}g)!`,
            recommendation: 'Great job meeting your protein goals'
        });
    }
    
    if (mockNutrients.fiber_g < 20) {
        insights.push({
            type: 'info',
            title: 'Could Use More Fiber',
            message: `Your fiber intake is ${mockNutrients.fiber_g.toFixed(1)}g today. Fruits, vegetables, and whole grains are great sources.`,
            recommendation: 'Add berries to breakfast or vegetables to dinner'
        });
    }
    
    if (mockNutrients.calories < 1200) {
        insights.push({
            type: 'warning',
            title: 'Low Calorie Intake',
            message: `You've consumed ${Math.round(mockNutrients.calories)} calories today. Make sure you're eating enough to fuel your body.`,
            recommendation: 'Consider adding healthy snacks like nuts or yogurt'
        });
    } else if (mockNutrients.calories > 2500) {
        insights.push({
            type: 'warning',
            title: 'High Calorie Intake',
            message: `You've consumed ${Math.round(mockNutrients.calories)} calories today. Consider lighter options if weight management is a goal.`,
            recommendation: 'Try swapping sugary drinks for water or herbal tea'
        });
    }
    
    // Always add a general suggestion
    insights.push({
        type: 'info',
        title: 'Keep Tracking!',
        message: 'Consistent food logging helps you understand your eating patterns and make informed choices.',
        recommendation: 'Log your meals throughout the day for best insights'
    });
    
    return insights;
}

function getInsightIcon(type) {
    switch (type) {
        case 'info': return '💡';
        case 'warning': return '⚠️';
        case 'success': return '✅';
        default: return '📝';
    }
}

// Make functions globally available for debugging
window.loadTodayNutrients = loadTodayNutrients;
window.loadInsights = loadInsights;
window.loadRecentEntries = loadRecentEntries;
}