#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n\nWelcome to My Salon, how can I help you?\n"

SCHEDULE_TIME() {
  CUSTOMER_ID=$($PSQL "select customer_id from customers where phone = '$CUSTOMER_PHONE'")

  echo -e "\nWhat time would you like your ${SERVICE_SELECTED,,}, $CUSTOMER_NAME?"

  read SERVICE_TIME

  $PSQL "insert into appointments(customer_id, service_id, time) values($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

  echo -e "\nI have put you down for a ${SERVICE_SELECTED,,} at $SERVICE_TIME, $CUSTOMER_NAME.\n"
}

ENTER_NAME() {
  echo -e "\nI don't have a record for that phone number, what's your name?"

  read CUSTOMER_NAME

  $PSQL "insert into customers(phone, name) values('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"

  SCHEDULE_TIME
}

ENTER_PHONE() {
  echo -e "\nWhat's your phone number?"

  read CUSTOMER_PHONE

  CUSTOMER_NAME=$($PSQL "select name from customers where phone='$CUSTOMER_PHONE'")

  if [[ -z $CUSTOMER_NAME ]]
  then
    ENTER_NAME
  else
    SCHEDULE_TIME
  fi
}

SELECT_SERVICE() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  $PSQL "select service_id, name from services" | while IFS="|" read SERVICE_ID SERVICE
  do
    echo "$SERVICE_ID) $SERVICE"
  done

  read SERVICE_ID_SELECTED

  CHECK_SERVICE_ID=$($PSQL "select service_id from services where service_id = $SERVICE_ID_SELECTED")

  if [[ -z $CHECK_SERVICE_ID ]]
  then
    SELECT_SERVICE "I could not find that service. What would you like today?"
  else
    SERVICE_SELECTED=$($PSQL "select name from services where service_id = $SERVICE_ID_SELECTED")
    ENTER_PHONE
  fi
}

SELECT_SERVICE


