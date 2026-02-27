workspace {
    name "Система управления недвижимостью"
    description "Платформа для поиска, аренды и продажи объектов недвижимости. Позволяет пользователям искать жилье по параметрам, владельцам — размещать объявления и управлять заявками на просмотр, а администраторам — модерировать контент."

    !identifiers hierarchical

    model {
        // --- Основная система ---
        platform = softwareSystem "Платформа недвижимости" "Единая платформа для поиска, аренды и продажи недвижимости" {
            // --- Контейнеры ---
            webApp = container "Web Application" "Single Page Application" "React, TypeScript, Zustand" "Web" {
                description "Предоставляет пользовательский интерфейс для поиска объектов, просмотра деталей и управления заявками."
            }

            apiService = container "API Service" "REST API Backend" "Go, Gin Framework" "API" {
                description "Обрабатывает бизнес-логику, валидацию данных, управление сессиями и интеграцию с внешними сервисами."
            }

            database = container "Database" "Relational Database" "PostgreSQL" "Database" {
                description "Хранит данные пользователей, объекты недвижимости, заявки на просмотр и историю транзакций."
            }

            cache = container "Cache" "In-Memory Data Store" "Redis" "Database" {
                description "Кэширование результатов частых поисковых запросов и хранение сессий пользователей."
            }

            // --- Взаимодействие между контейнерами ---
            webApp -> apiService "Делает REST запросы (JSON)" "HTTPS/REST"
            apiService -> database "Читает/Записывает данные" "JDBC/SQL"
            apiService -> cache "Кэширует запросы / Хранит сессии" "TCP/Redis Protocol"
        }
        
        // --- Роли пользователей ---
        seeker = person "Искатель недвижимости" "Пользователь, который ищет объект для покупки или аренды" {
            // --- Связи ---
            -> platform "Ищет объекты" "HTTPS/Web"
            -> platform "Записывается на просмотр" "HTTPS/Web"
        }

        owner = person "Владелец/Агент" "Пользователь, который размещает объекты недвижимости" {
            // --- Связи ---
            -> platform "Добавляет объекты" "HTTPS/Web"
            -> platform "Управляет статусами заявок" "HTTPS/Web"
        }

        admin = person "Администратор" "Сотрудник системы, модерирующий контент" {
            // --- Связи ---
            -> platform "Модерирует контент" "HTTPS/Web"
        }

        // --- Внешние системы ---
        paymentGateway = softwareSystem "Платежный шлюз" "Внешняя система для обработки платежей" "External"
        notificationService = softwareSystem "Сервис уведомлений Email/SMS" "Внешний провайдер Email/SMS рассылок" "External"
        mapService = softwareSystem "Картографический сервис" "Внешний API карт" "External"
    
        // --- Связи ---
        platform -> paymentGateway "Инициирует транзакцию оплаты" "HTTPS/REST"
        platform -> notificationService "Отправляет подтверждения и уведомления" "HTTPS/REST"
        platform -> mapService "Запрашивает тайлы карт и геокодирование" "HTTPS/REST"

        seeker -> platform.webApp "Использует браузер для поиска и записи" "HTTPS"
        owner -> platform.webApp "Управляет объектами и заявками" "HTTPS"
        admin -> platform.webApp "Модерирует контент" "HTTPS"

        platform.apiService -> paymentGateway "Инициирует транзакцию оплаты" "HTTPS/REST"
        platform.apiService -> notificationService "Отправляет подтверждения и уведомления" "HTTPS/REST"

        platform.webApp -> mapService "Загружает тайлы карт и виджеты" "HTTPS/JS-API"
    }

    views {
        // --- Диаграмма Контекста (C1) ---
        systemContext platform "systemContext" "Диаграмма контекста системы недвижимости" {
            include *
            autolayout lr
        }

        // --- Диаграмма Контейнеров (C2) ---
        container platform "containerDiagram" "Диаграмма контейнеров платформы" {
            include *
            autolayout lr
        }

        // --- Динамическая диаграмма ---
        dynamic platform "bookingViewingDynamic" "Сценарий: Запись на просмотр объекта" {
            seeker -> platform.webApp "1. Выбирает объект и нажимает 'Записаться на просмотр'"
            platform.webApp -> platform.apiService "2. Отправляет запрос на бронирование (JSON)"
            platform.apiService -> platform.database "3. Проверяет доступность слота времени (SELECT)"
            platform.apiService -> platform.database "4. Создает запись о просмотре (INSERT)"
            platform.apiService -> platform.cache "5. Обновляет кэш занятых слотов"
            platform.apiService -> notificationService "6. Отправляет Email/SMS уведомление владельцу"
            platform.apiService -> platform.webApp "7. Возвращает результат 'Успешно'"
            platform.webApp -> seeker "8. Показывает подтверждение записи"
        
            autolayout lr
        }

        styles {
            element "Database" {
                shape Cylinder
                background #dbeafe 
                color #000000
                stroke #1e40af
            }

            element "External" {
                background #e5e7eb
                color #000000
                stroke #9ca3af
            }

            element "API" {
                shape Box
                background #d1fae5
                color #000000
                stroke #065f46
            }

            element "Web" {
                shape Box
                background #ffedd5
                color #000000
                stroke #c2410c
            }

            element "Person" {
                shape Person
                background #123456
                color #f0f0f0
                stroke #0f0f0f
            }
        }
    }
}