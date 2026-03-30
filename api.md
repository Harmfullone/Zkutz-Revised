{
  "info": {
    "_postman_id": "7c8e56d5-92ec-476a-8cae-6bc24a8cf928",
    "name": "API gateway",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json",
    "_exporter_id": "46641209"
  },
  "item": [
    {
      "name": "Auth service",
      "item": [
        {
          "name": "Auth register",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"email\": \"tesyt@gmail.com\",\r\n    \"mobile_number\": \"+917382011668\",\r\n    \"user_role\": \"user\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/register",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "register"
              ]
            }
          },
          "response": []
        },
        {
          "name": "login Otp sender",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"username\": \"mycreations2015@gmail.com\",\r\n    \"user_role\": \"user\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/login-step-1",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "login-step-1"
              ]
            }
          },
          "response": []
        },
        {
          "name": "login Otp validate",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"username\": \"mycreations2015@gmail.com\",\r\n    \"otp_value\": \"346258\",\r\n    \"isLoginMethodEmail\": true\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/login-step-2",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "login-step-2"
              ]
            }
          },
          "response": []
        },
        {
          "name": "validate email",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"email\": \"mycreations2015@gmail.com\",\r\n    \"otp\": \"808901\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/verify-email",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "verify-email"
              ]
            }
          },
          "response": []
        },
        {
          "name": "generate email otp",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"email\": \"mycreations2015@gmail.com\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/generate-email-otp",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "generate-email-otp"
              ]
            }
          },
          "response": []
        },
        {
          "name": "generate mobile otp",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"mobile_number\": \"+919381749159\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/generate-mobile-otp",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "generate-mobile-otp"
              ]
            }
          },
          "response": []
        },
        {
          "name": "validate mobile",
          "request": {
            "method": "POST",
            "header": [],
            "body": {
              "mode": "raw",
              "raw": "{\r\n    \"mobile_number\": \"+919381749159\",\r\n    \"otp\": \"211503\"\r\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "url": {
              "raw": "{{url}}/auth/verify-mobile",
              "host": [
                "{{url}}"
              ],
              "path": [
                "auth",
                "verify-mobile"
              ]
            }
          },
          "response": []
        },
        {
          "name": "check session",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer {{token}}",
                "type": "text"
              }
            ],
            "url": {
              "raw": "{{url}}/api/auth/check-session",
              "host": [
                "{{url}}"
              ],
              "path": [
                "api",
                "auth",
                "check-session"
              ]
            },
            "description": "## Check Session API\n\nThis endpoint is used to verify the current authentication session of the user. It checks whether the user's session is still valid and active.\n\n### Request\n\n- **Method**: POST\n    \n- **Endpoint**: `{{url}}/api/auth/check-session`\n    \n\n### Expected Input Parameters\n\nThis endpoint does not require any specific input parameters in the request body. It is a simple request to check the session status.\n\n### Response Structure\n\nThe response will return a JSON object. The following details are included:\n\n- **Status Code**:\n    \n    - `401 Unauthorized`: Indicates that the session is no longer valid or the user is not authenticated.\n        \n- **Response Body**:\n    \n    - `message`: A string that may provide additional information regarding the session status. In this case, it is an empty string.\n        \n\n### Example Response\n\n``` json\n{\n  \"message\": \"\"\n}\n\n ```\n\n### Notes\n\n- A `401 Unauthorized` status indicates that the user needs to log in again to establish a valid session.\n    \n- Ensure that proper authentication tokens or credentials are included in the request headers if required by the API."
          },
          "response": []
        }
      ]
    },
    {
      "name": "Barber API",
      "item": [
        {
          "name": "Booking",
          "item": [
            {
              "name": "get available slots booking",
              "protocolProfileBehavior": {
                "disableBodyPruning": true
              },
              "request": {
                "method": "GET",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "date",
                      "value": "2025-01-31",
                      "type": "text"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/booking/shop/{{shop_id}}/slots",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "booking",
                    "shop",
                    "{{shop_id}}",
                    "slots"
                  ],
                  "query": [
                    {
                      "key": "",
                      "value": "21",
                      "disabled": true
                    },
                    {
                      "key": "date",
                      "value": "2024-10-19",
                      "disabled": true
                    }
                  ]
                }
              },
              "response": []
            },
            {
              "name": "create booking Local",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"service_ids\": [\r\n        \"{{service_id}}\"\r\n    ],\r\n    \"date\": \"2024-09-20\",\r\n    \"time\": \"10:00:00\",\r\n    \"user_id\": \"{{user_id}}\",\r\n    \"total_price\": 1000\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/booking/shop/{{shop_id}}/create",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "booking",
                    "shop",
                    "{{shop_id}}",
                    "create"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "update_booking_status",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n  \"booking_id\": \"{{booking_id}}\",\r\n  \"status\": \"2\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/booking/update_booking_status",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "booking",
                    "update_booking_status"
                  ]
                },
                "description": "Generated from cURL: curl --location 'http://localhost:8000/booking/update_booking_status' \\\r\n--header 'Content-Type: application/json' \\\r\n--data '{\r\n  \"booking_id\": \"953109f7-5e78-4d23-b6e3-3069452c5c0c\",\r\n  \"status\": \"2\"\r\n}'"
              },
              "response": []
            },
            {
              "name": "get shop upcoming bookings",
              "protocolProfileBehavior": {
                "disableBodyPruning": true
              },
              "request": {
                "method": "GET",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "shop_id",
                      "value": "5a396c35-2194-416d-9b76-f2f3fc829e3a",
                      "type": "text"
                    },
                    {
                      "key": "date",
                      "value": "2024-09-26",
                      "type": "text"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/booking/shop/{{shop_id}}/get_bookings?status=1",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "booking",
                    "shop",
                    "{{shop_id}}",
                    "get_bookings"
                  ],
                  "query": [
                    {
                      "key": "status",
                      "value": "1"
                    }
                  ]
                },
                "description": "Generated from cURL: curl --location --request GET 'http://127.0.0.1:8000/booking/shop/5a396c35-2194-416d-9b76-f2f3fc829e3a/get_bookings?status=1' \\\r\n--form 'shop_id=\"5a396c35-2194-416d-9b76-f2f3fc829e3a\"' \\\r\n--form 'date=\"2024-09-26\""
              },
              "response": []
            }
          ]
        },
        {
          "name": "shop-service",
          "item": [
            {
              "name": "create shop service",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "name",
                      "value": "Waxing-2",
                      "type": "text"
                    },
                    {
                      "key": "description",
                      "value": "Rocking-2",
                      "type": "text"
                    },
                    {
                      "key": "price",
                      "value": "250.1",
                      "type": "text"
                    },
                    {
                      "key": "duration",
                      "value": "30",
                      "type": "text"
                    },
                    {
                      "key": "images",
                      "type": "file",
                      "src": [
                        "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_01_3840x2400.jpg",
                        "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_02_3840x2400.jpg"
                      ]
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/add-service",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "add-service"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "update-shop-service",
              "request": {
                "method": "PUT",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"name\": \"Waxing123\",\r\n    \"description\": \"Updated description 1\",\r\n    \"price\": 19.99,\r\n    \"duration\": 45\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/service/{{service_id}}/update-service",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "service",
                    "{{service_id}}",
                    "update-service"
                  ]
                },
                "description": "Generated from cURL: curl -X PUT http://localhost:8000/update-service/ \\\r\n     -H \"Content-Type: application/json\" \\\r\n     -d '{\r\n           \"service_id\": \"746c3301-fb8f-4d63-8e70-674071a353fe\",  # Replace with actual UUID\r\n           \"shop_id\": \"746c3301-fb8f-4d63-8e70-674071a353fe\",\r\n           \"name\": \"Updated Service Name\",\r\n           \"description\": \"Updated description\",\r\n           \"price\": 29.99,\r\n           \"duration\": 45\r\n         }'\r\n"
              },
              "response": []
            },
            {
              "name": "create-shop-preferences",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"booking_enable\": true,\r\n    \"confirmation_required\": true,\r\n    \"disable_weekend\": true,\r\n    \"available_booking_months\": 1,\r\n    \"max_booking_per_day\": 5,\r\n    \"start_time\": \"09:00:00\",\r\n    \"end_time\": \"17:00:00\",\r\n    \"period_of_each_booking\": \"30\",\r\n    \"max_booking_per_time\": 3\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/create-preferences",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "create-preferences"
                  ]
                },
                "description": "Generated from cURL: curl -X POST http://localhost:8000/shop-preferences/ \\\r\n     -H \"Content-Type: application/json\" \\\r\n     -d '{\r\n           \"booking_enable\": true,\r\n           \"confirmation_required\": true,\r\n           \"disable_weekend\": true,\r\n           \"available_booking_months\": 1,\r\n           \"max_booking_per_day\": 5,\r\n           \"start_time\": \"09:00:00\",\r\n           \"end_time\": \"17:00:00\",\r\n           \"period_of_each_booking\": \"30\",\r\n           \"max_booking_per_time\": 3,\r\n           \"shop_id\": \"shop123\"\r\n         }'\r\n"
              },
              "response": []
            },
            {
              "name": "update-shop-preferences",
              "request": {
                "method": "PUT",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"booking_enable\": false,\r\n    \"confirmation_required\": true,\r\n    \"start_time\": \"10:00:00\",\r\n    \"end_time\": \"18:00:00\",\r\n    \"max_booking_per_day\": 0,\r\n    \"period_of_each_booking\": \"\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/update-preferences",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "update-preferences"
                  ]
                },
                "description": "Generated from cURL: curl -X PUT http://localhost:8000/update-shop-preferences/ \\\r\n     -H \"Content-Type: application/json\" \\\r\n     -d '{\r\n           \"shop_id\": \"746c3301-fb8f-4d63-8e70-674071a353fe\",\r\n           \"booking_enable\": false,\r\n           \"confirmation_required\": true,\r\n           \"start_time\": \"10:00:00\",\r\n           \"end_time\": \"18:00:00\"\r\n         }'\r\n"
              },
              "response": []
            },
            {
              "name": "disable slot",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"shop_id\": \"{{shop_id}}\",\r\n    \"time\": \"15:00\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/disable-slot",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "disable-slot"
                  ]
                },
                "description": "Generated from cURL: curl -X POST http://<your-server-url>/api/shop/disable-slot/ \\\r\n-H \"Content-Type: application/json\" \\\r\n-d '{\r\n    \"shop_id\": \"<shop_id>\",\r\n    \"time\": \"14:00\"\r\n}'\r\n"
              },
              "response": []
            },
            {
              "name": "get_shops_nearby",
              "protocolProfileBehavior": {
                "disableBodyPruning": true
              },
              "request": {
                "method": "GET",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"latitude\": 12.9740,\r\n    \"longitude\": 77.5970,\r\n    \"page\": 1,\r\n    \"per_page\": 10\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/app/user/{{user_id}}/get_shops_nearby",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "user",
                    "{{user_id}}",
                    "get_shops_nearby"
                  ]
                },
                "description": "Generated from cURL: curl -X POST http://localhost:8000/get_shops_nearby/ \\\r\n     -H \"Content-Type: application/json\" \\\r\n     -d '{\"latitude\": 12.9715987, \"longitude\": 77.5945627, \"page\": 1, \"per_page\": 10}'\r\n"
              },
              "response": []
            }
          ]
        },
        {
          "name": "shop-profile",
          "item": [
            {
              "name": "update Shop profile",
              "request": {
                "method": "PUT",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "shop_name",
                      "value": "Uday-3",
                      "type": "text"
                    },
                    {
                      "key": "about_us",
                      "value": "Slave",
                      "type": "text"
                    },
                    {
                      "key": "email",
                      "value": "yoyo@gmail.com",
                      "type": "text"
                    },
                    {
                      "key": "phone_number",
                      "value": "1234567890",
                      "type": "text"
                    },
                    {
                      "key": "address",
                      "value": "nkrfnifne",
                      "type": "text"
                    },
                    {
                      "key": "latitude",
                      "value": "12.9750",
                      "type": "text"
                    },
                    {
                      "key": "longitude",
                      "value": "17.5980",
                      "type": "text"
                    },
                    {
                      "key": "venue_amenities",
                      "value": "ven1",
                      "type": "text"
                    },
                    {
                      "key": "venue_amenities",
                      "value": "ven2",
                      "type": "text"
                    },
                    {
                      "key": "images",
                      "type": "file",
                      "src": "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_03_3840x2400.jpg"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/update-profile",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "update-profile"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "create Shop profile",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "shop_name",
                      "value": "Uday2",
                      "type": "text"
                    },
                    {
                      "key": "about_us",
                      "value": "Slave",
                      "type": "text"
                    },
                    {
                      "key": "email",
                      "value": "yoy1o@gmail.com",
                      "type": "text"
                    },
                    {
                      "key": "phone_number",
                      "value": "1234567890",
                      "type": "text"
                    },
                    {
                      "key": "address",
                      "value": "nkrfnifne",
                      "type": "text"
                    },
                    {
                      "key": "latitude",
                      "value": "12.9716",
                      "type": "text"
                    },
                    {
                      "key": "longitude",
                      "value": "77.5946",
                      "type": "text"
                    },
                    {
                      "key": "images",
                      "type": "file",
                      "src": "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_03_3840x2400.jpg"
                    },
                    {
                      "key": "venue_amenities",
                      "value": "venue1",
                      "type": "text"
                    },
                    {
                      "key": "venue_amenities",
                      "value": "venue2",
                      "type": "text"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/shop/create-profile",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "create-profile"
                  ]
                }
              },
              "response": []
            }
          ]
        },
        {
          "name": "user",
          "item": [
            {
              "name": "register",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "email",
                      "value": "yoyo1",
                      "type": "text"
                    },
                    {
                      "key": "mobile_number",
                      "value": "1234560021",
                      "type": "text"
                    },
                    {
                      "key": "confirm_password",
                      "value": "mama",
                      "type": "text",
                      "disabled": true
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/user/register",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "register"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "create user profile",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "first_name",
                      "value": "yoyo",
                      "type": "text"
                    },
                    {
                      "key": "last_name",
                      "value": "hello",
                      "type": "text"
                    },
                    {
                      "key": "profile_picture",
                      "type": "file",
                      "src": "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_03_3840x2400.jpg"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/user/{{user_id}}/profile/create",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "{{user_id}}",
                    "profile",
                    "create"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "update profile",
              "request": {
                "method": "PUT",
                "header": [],
                "body": {
                  "mode": "formdata",
                  "formdata": [
                    {
                      "key": "first_name",
                      "value": "yoyo",
                      "type": "text"
                    },
                    {
                      "key": "last_name",
                      "value": "hello",
                      "type": "text"
                    },
                    {
                      "key": "profile_picture",
                      "type": "file",
                      "src": "/C:/Users/mycre/OneDrive/Pictures/Nitro/Nitro_Wallpaper_01_3840x2400.jpg"
                    }
                  ]
                },
                "url": {
                  "raw": "{{url}}/api/user/{{user_id}}/profile/update",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "{{user_id}}",
                    "profile",
                    "update"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "user review for shop",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"review_body\": \"Yoyo\",\r\n    \"rating\": 5\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop-settings/shop/{{shop_id}}/add-review",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop-settings",
                    "shop",
                    "{{shop_id}}",
                    "add-review"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "Get user bookings",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/user/{{user_id}}/get-bookings",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "{{user_id}}",
                    "get-bookings"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "create user bookmarks",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"shop_id\": \"{{shop_id}}\",\r\n    \"bookmark_flag\": true\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/user/{{user_id}}/create-bookmark",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "{{user_id}}",
                    "create-bookmark"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "get bookmarks",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/user/{{user-id}}/bookmarks?page=1&page_size=2",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "user",
                    "{{user-id}}",
                    "bookmarks"
                  ],
                  "query": [
                    {
                      "key": "page",
                      "value": "1"
                    },
                    {
                      "key": "page_size",
                      "value": "2"
                    }
                  ]
                }
              },
              "response": []
            }
          ]
        },
        {
          "name": "shop",
          "item": [
            {
              "name": "create barber details",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+123456780\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/create-barber-details",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "create-barber-details"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \"http://your-api-endpoint/shop/{shop_id}/barber\" \\\r\n-H \"Content-Type: application/json\" \\\r\n-d '{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+1234567890\"\r\n}'"
              },
              "response": []
            },
            {
              "name": "get all barbers",
              "request": {
                "method": "GET",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/get-barbers",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "get-barbers"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \"http://your-api-endpoint/shop/{shop_id}/barber\" \\\r\n-H \"Content-Type: application/json\" \\\r\n-d '{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+1234567890\"\r\n}'"
              },
              "response": []
            },
            {
              "name": "update barber details",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+123456780\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/{{barber_id}}/update-barber-details",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "{{barber_id}}",
                    "update-barber-details"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \"http://your-api-endpoint/shop/{shop_id}/barber\" \\\r\n-H \"Content-Type: application/json\" \\\r\n-d '{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+1234567890\"\r\n}'"
              },
              "response": []
            },
            {
              "name": "delete barber details",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+123456780\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/{{barber_id}}/delete-barber-details",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "{{barber_id}}",
                    "delete-barber-details"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \"http://your-api-endpoint/shop/{shop_id}/barber\" \\\r\n-H \"Content-Type: application/json\" \\\r\n-d '{\r\n  \"barber_name\": \"John Doe\",\r\n  \"phone_number\": \"+1234567890\"\r\n}'"
              },
              "response": []
            },
            {
              "name": "Shop Earnings",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/earnings",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "earnings"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "disable time slot",
              "request": {
                "method": "POST",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"time\": \"10:00\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/shop/{{shop_id}}/disable-slot",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "shop",
                    "{{shop_id}}",
                    "disable-slot"
                  ]
                }
              },
              "response": []
            }
          ]
        },
        {
          "name": "app",
          "item": [
            {
              "name": "get shop details",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/app/shop/{{shop_id}}/get_shop_details",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "shop",
                    "{{shop_id}}",
                    "get_shop_details"
                  ]
                }
              },
              "response": []
            },
            {
              "name": "list-shop-services",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/app/shop/{{shop_id}}/services?page=1&per_page=5",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "shop",
                    "{{shop_id}}",
                    "services"
                  ],
                  "query": [
                    {
                      "key": "page",
                      "value": "1"
                    },
                    {
                      "key": "per_page",
                      "value": "5"
                    }
                  ]
                },
                "description": "Generated from cURL: curl -X GET \"http://localhost:8000/api/shop/123e4567-e89b-12d3-a456-426614174000/services/?page=1&per_page=5\"\r\n"
              },
              "response": []
            },
            {
              "name": "list-shop-reviews",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/app/shop/{{shop_id}}/reviews?page=1&per_page=5",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "shop",
                    "{{shop_id}}",
                    "reviews"
                  ],
                  "query": [
                    {
                      "key": "page",
                      "value": "1"
                    },
                    {
                      "key": "per_page",
                      "value": "5"
                    }
                  ]
                },
                "description": "Generated from cURL: curl -X GET \"http://localhost:8000/api/shop/123e4567-e89b-12d3-a456-426614174000/services/?page=1&per_page=5\"\r\n"
              },
              "response": []
            },
            {
              "name": "sort by dist/cost",
              "request": {
                "method": "GET",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "url": {
                  "raw": "{{url}}/api/app/sort_shops?latitude=12.9716&longitude=77.5946&sort_type=cost&page=1&page_size=10",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "sort_shops"
                  ],
                  "query": [
                    {
                      "key": "latitude",
                      "value": "12.9716"
                    },
                    {
                      "key": "longitude",
                      "value": "77.5946"
                    },
                    {
                      "key": "sort_type",
                      "value": "cost"
                    },
                    {
                      "key": "page",
                      "value": "1"
                    },
                    {
                      "key": "page_size",
                      "value": "10"
                    }
                  ]
                },
                "description": "Generated from cURL: curl -X GET \"http://localhost:8000/api/shops/?latitude=34.052235&longitude=-118.243683&filter_by=distance&page=1&page_size=10\" \\\n-H \"Content-Type: application/json\"\n"
              },
              "response": []
            },
            {
              "name": "filter by dist/cost",
              "request": {
                "method": "GET",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "url": {
                  "raw": "{{url}}/api/app/filter_shops?latitude=12.9716&longitude=77.5946&distance_range=0,10000&page=1&page_size=10&cost_range=1,3000&shop_name=",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "app",
                    "filter_shops"
                  ],
                  "query": [
                    {
                      "key": "latitude",
                      "value": "12.9716"
                    },
                    {
                      "key": "longitude",
                      "value": "77.5946"
                    },
                    {
                      "key": "distance_range",
                      "value": "0,10000"
                    },
                    {
                      "key": "page",
                      "value": "1"
                    },
                    {
                      "key": "page_size",
                      "value": "10"
                    },
                    {
                      "key": "cost_range",
                      "value": "1,3000"
                    },
                    {
                      "key": "shop_name",
                      "value": ""
                    }
                  ]
                },
                "description": "Generated from cURL: curl -X GET \"http://localhost:8000/api/shops/?latitude=34.052235&longitude=-118.243683&filter_by=distance&page=1&page_size=10\" \\\n-H \"Content-Type: application/json\"\n"
              },
              "response": []
            }
          ]
        },
        {
          "name": "admin",
          "item": [
            {
              "name": "create_tax_detail",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"tax_id\": \"GST002\",\r\n    \"tax_name\": \"SGST\",\r\n    \"tax_percentage\": \"9.00\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/billing/create_tax_detail",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "create_tax_detail"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \\\n     -H \"Content-Type: application/json\" \\\n     -d '{\"tax_id\": \"GST001\", \"tax_name\": \"CGST\", \"tax_percentage\": \"9.00\"}' \\\n     http://localhost:8000/create_tax_detail/\n"
              },
              "response": []
            },
            {
              "name": "create_coupon",
              "request": {
                "method": "POST",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"discount_percentage\": 10,\r\n    \"expiration_date\": \"2025-12-31\",\r\n    \"description\": \"Special holiday discount\",\r\n    \"terms_and_conditions\": \"Valid only once per user.\",\r\n    \"is_active\": true\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/billing/create_coupon",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "create_coupon"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \\\n     -H \"Content-Type: application/json\" \\\n     -d '{\"tax_id\": \"GST001\", \"tax_name\": \"CGST\", \"tax_percentage\": \"9.00\"}' \\\n     http://localhost:8000/create_tax_detail/\n"
              },
              "response": []
            },
            {
              "name": "update_coupon",
              "request": {
                "method": "PUT",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"discount_percentage\": 15,\r\n    \"expiration_date\": \"2025-12-31\",\r\n    \"description\": \"Special holiday discount 1\",\r\n    \"terms_and_conditions\": \"Valid only once per user.\",\r\n    \"is_active\": true\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/billing/update_coupon/79b76033-2e74-44f2-b80b-1eefef7207ed",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "update_coupon",
                    "79b76033-2e74-44f2-b80b-1eefef7207ed"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \\\n     -H \"Content-Type: application/json\" \\\n     -d '{\"tax_id\": \"GST001\", \"tax_name\": \"CGST\", \"tax_percentage\": \"9.00\"}' \\\n     http://localhost:8000/create_tax_detail/\n"
              },
              "response": []
            },
            {
              "name": "update_tax_detail",
              "request": {
                "method": "PUT",
                "header": [
                  {
                    "key": "Content-Type",
                    "value": "application/json"
                  }
                ],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"tax_id\": \"GST002\",\r\n    \"tax_name\": \"SGST\",\r\n    \"tax_percentage\": \"9.00\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/billing/update_tax_detail",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "update_tax_detail"
                  ]
                },
                "description": "Generated from cURL: curl -X POST \\\n     -H \"Content-Type: application/json\" \\\n     -d '{\"tax_id\": \"GST001\", \"tax_name\": \"CGST\", \"tax_percentage\": \"9.00\"}' \\\n     http://localhost:8000/create_tax_detail/\n"
              },
              "response": []
            },
            {
              "name": "all_tax_details",
              "request": {
                "method": "GET",
                "header": [],
                "url": {
                  "raw": "{{url}}/api/billing/get_tax_details",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "get_tax_details"
                  ]
                },
                "description": "Generated from cURL: curl http://localhost:8000/all_tax_details/\n"
              },
              "response": []
            }
          ]
        },
        {
          "name": "Billing",
          "item": [
            {
              "name": "Calculate Cart Value",
              "protocolProfileBehavior": {
                "disableBodyPruning": true
              },
              "request": {
                "method": "GET",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"gross_cost\": 200,\r\n    \"other_charges\": 50\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/billing/cal_cart_value",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "billing",
                    "cal_cart_value"
                  ]
                }
              },
              "response": []
            }
          ]
        },
        {
          "name": "payments",
          "item": [
            {
              "name": "http://api.zkutz.com/api/booking/shop/{{shop_id}}/get_all_bookings",
              "request": {
                "method": "GET",
                "header": [
                  {
                    "key": "Authorization",
                    "value": "Bearer {{token}}",
                    "type": "text"
                  }
                ],
                "url": {
                  "raw": "http://api.zkutz.com/api/booking/shop/{{shop_id}}/get_all_bookings",
                  "protocol": "http",
                  "host": [
                    "api",
                    "zkutz",
                    "com"
                  ],
                  "path": [
                    "api",
                    "booking",
                    "shop",
                    "{{shop_id}}",
                    "get_all_bookings"
                  ]
                },
                "description": "Generated from cURL: curl --location 'http://api.zkutz.com/api/booking/shop/{{shop_id}}/get_all_bookings'"
              },
              "response": []
            },
            {
              "name": "Payment Handler",
              "protocolProfileBehavior": {
                "disableBodyPruning": true
              },
              "request": {
                "method": "GET",
                "header": [],
                "body": {
                  "mode": "raw",
                  "raw": "{\r\n    \"razorpay_payment_id\": \"\",\r\n    \"razorpay_order_id\": \"\",\r\n    \"razorpay_signature\": \"\"\r\n}",
                  "options": {
                    "raw": {
                      "language": "json"
                    }
                  }
                },
                "url": {
                  "raw": "{{url}}/api/payment/payment_handler",
                  "host": [
                    "{{url}}"
                  ],
                  "path": [
                    "api",
                    "payment",
                    "payment_handler"
                  ]
                }
              },
              "response": []
            }
          ]
        }
      ],
      "event": [
        {
          "listen": "prerequest",
          "script": {
            "type": "text/javascript",
            "packages": {},
            "exec": [
              "pm.request.headers.add({key: 'Authorization', value: 'Bearer {{token}}' })"
            ]
          }
        },
        {
          "listen": "test",
          "script": {
            "type": "text/javascript",
            "packages": {},
            "exec": [
              ""
            ]
          }
        }
      ]
    }
  ],
  "variable": [
    {
      "key": "url",
      "value": "http://api.zkutz.com",
      "type": "default"
    },
    {
      "key": "token",
      "value": "",
      "type": "default"
    }
  ]
}