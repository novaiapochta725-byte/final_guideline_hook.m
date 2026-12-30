#import <Foundation/Foundation.h>
#import <objc/runtime.h>


static void (*original_setHideGuidelinesMode)(id, SEL, BOOL);

static void hooked_setHideGuidelinesMode(id self, SEL _cmd, BOOL hide) {
    NSLog(@"[GuidelineHook] setHideGuidelinesMode called with: %d", hide);
    
    if (hide) {
        NSLog(@"[GuidelineHook] ✋ БЛОКИРУЕМ скрытие guideline!");
        NSLog(@"[GuidelineHook] ✅ Guideline останется видимым в Lucky Shot!");
        
        if (original_setHideGuidelinesMode) {
            original_setHideGuidelinesMode(self, _cmd, NO);
        }
        return;
    }
    
    NSLog(@"[GuidelineHook] ✅ Разрешаем показ guideline");
    if (original_setHideGuidelinesMode) {
        original_setHideGuidelinesMode(self, _cmd, hide);
    }
}

static Class findClassWithMethod(const char *methodName) {
    unsigned int classCount;
    Class *classes = objc_copyClassList(&classCount);
    Class foundClass = nil;
    
    for (unsigned int i = 0; i < classCount; i++) {
        Class cls = classes[i];
        
        if (class_getInstanceMethod(cls, NSSelectorFromString(@(methodName)))) {
            NSLog(@"[GuidelineHook] ✅ Найден класс с методом %s: %s", 
                  methodName, class_getName(cls));
            foundClass = cls;
            break;
        }
        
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
            
            targetClass = findClassWithMethod("hideGuidelinesMode:");
            if (targetClass) {
                NSLog(@"[GuidelineHook] ✅ Найден альтернативный метод hideGuidelinesMode:");
            }
            
            targetClass = findClassWithMethod("setNoGuidelinesOffline:");
            if (targetClass) {
                NSLog(@"[GuidelineHook] ✅ Найден альтернативный метод setNoGuidelinesOffline:");
            }
        }
    }
    
    NSLog(@"========================================");
    NSLog(@"[GuidelineHook] 🏁 Инициализация завершена");
    NSLog(@"========================================");
}

