#import <Foundation/Foundation.h>
#import <objc/runtime.h>

// ==============================================================================
// ФИНАЛЬНЫЙ ХУК: setHideGuidelinesMode
// ==============================================================================
// Этот метод РЕАЛЬНО управляет отображением guideline в игре!
// Lucky Shot вызывает setHideGuidelinesMode:YES чтобы скрыть траекторию
// Мы перехватываем и БЛОКИРУЕМ это!
// ==============================================================================

static void (*original_setHideGuidelinesMode)(id, SEL, BOOL);

static void hooked_setHideGuidelinesMode(id self, SEL _cmd, BOOL hide) {
    NSLog(@"[GuidelineHook] setHideGuidelinesMode called with: %d", hide);
    
    if (hide) {
        NSLog(@"[GuidelineHook] ✋ БЛОКИРУЕМ скрытие guideline!");
        NSLog(@"[GuidelineHook] ✅ Guideline останется видимым в Lucky Shot!");
        
        // НЕ вызываем оригинальный метод с YES
        // Вместо этого вызываем с NO (не скрывать)
        if (original_setHideGuidelinesMode) {
            original_setHideGuidelinesMode(self, _cmd, NO);
        }
        return;
    }
    
    // Если hide = NO (показать guideline), вызываем оригинальный метод
    NSLog(@"[GuidelineHook] ✅ Разрешаем показ guideline");
    if (original_setHideGuidelinesMode) {
        original_setHideGuidelinesMode(self, _cmd, hide);
    }
}

// Ищем класс, который содержит setHideGuidelinesMode
static Class findClassWithMethod(const char *methodName) {
    unsigned int classCount;
    Class *classes = objc_copyClassList(&classCount);
    Class foundClass = nil;
    
    for (unsigned int i = 0; i < classCount; i++) {
        Class cls = classes[i];
        
        // Проверяем instance methods
        if (class_getInstanceMethod(cls, NSSelectorFromString(@(methodName)))) {
            NSLog(@"[GuidelineHook] ✅ Найден класс с методом %s: %s", 
                  methodName, class_getName(cls));
            foundClass = cls;
            break;
        }
        
        // Проверяем class methods
        if (class_getClassMethod(cls, NSSelectorFromString(@(methodName)))) {
            NSLog(@"[GuidelineHook] ✅ Найден класс с class методом %s: %s", 
                  methodName, class_getName(cls));
            foundClass = cls;
            break;
        }
    }
    
    free(classes);
    return foundClass;
}

__attribute__((constructor))
static void initialize_guideline_hook(void) {
    NSLog(@"========================================");
    NSLog(@"[GuidelineHook] 🚀 Инициализация...");
    NSLog(@"========================================");
    
    @autoreleasepool {
        // Ищем класс с методом setHideGuidelinesMode:
        NSLog(@"[GuidelineHook] 🔍 Ищем класс с методом setHideGuidelinesMode:...");
        
        Class targetClass = findClassWithMethod("setHideGuidelinesMode:");
        
        if (targetClass) {
            NSLog(@"[GuidelineHook] ✅ Класс найден: %s", class_getName(targetClass));
            
            SEL selector = @selector(setHideGuidelinesMode:);
            Method originalMethod = class_getInstanceMethod(targetClass, selector);
            
            if (originalMethod) {
                NSLog(@"[GuidelineHook] ✅ Метод setHideGuidelinesMode: найден!");
                
                original_setHideGuidelinesMode = (void *)method_getImplementation(originalMethod);
                method_setImplementation(originalMethod, (IMP)hooked_setHideGuidelinesMode);
                
                NSLog(@"[GuidelineHook] ✅ Хук установлен успешно!");
                NSLog(@"[GuidelineHook] 🎯 Guideline будет виден в Lucky Shot!");
            } else {
                NSLog(@"[GuidelineHook] ❌ Метод setHideGuidelinesMode: не найден в классе");
            }
        } else {
            NSLog(@"[GuidelineHook] ❌ Класс с методом setHideGuidelinesMode: не найден");
            NSLog(@"[GuidelineHook] 💡 Попробуем альтернативные методы...");
            
            // Альтернатива 1: hideGuidelinesMode (без set)
            targetClass = findClassWithMethod("hideGuidelinesMode:");
            if (targetClass) {
                NSLog(@"[GuidelineHook] ✅ Найден альтернативный метод hideGuidelinesMode:");
                // TODO: захукать hideGuidelinesMode
            }
            
            // Альтернатива 2: noGuidelinesOffline
            targetClass = findClassWithMethod("setNoGuidelinesOffline:");
            if (targetClass) {
                NSLog(@"[GuidelineHook] ✅ Найден альтернативный метод setNoGuidelinesOffline:");
                // TODO: захукать setNoGuidelinesOffline
            }
        }
    }
    
    NSLog(@"========================================");
    NSLog(@"[GuidelineHook] 🏁 Инициализация завершена");
    NSLog(@"========================================");
}

