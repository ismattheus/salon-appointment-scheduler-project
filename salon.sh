#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ BRAT SALON ~~~~~\n"

MAIN() {
  if [[ $1 ]]
    then
      echo -e "\n$1"
  fi
  
  echo -e "Welcome to Brat Salon, how can I help you?\n"

  MENU

}

MENU() {
  # get service_id and name from services
  SERVICES=$($PSQL "SELECT service_id, name FROM services")

  # list the available services
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # read user selection
  read SERVICE_ID_SELECTED

  # validate it's a number
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
    MENU
    return
  fi

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_NAME ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
    MENU
    return
  fi

  echo -e "\nWhat's your phone nummber?"
  read CUSTOMER_PHONE

  EXISTING_CUSTOMER_PHONE=$($PSQL "SELECT phone FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  if [[ -z $EXISTING_CUSTOMER_PHONE ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    # insert phone and name into customers
    INSERT_CUSTOMER_PHONE_NAME=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi

  EXISTING_CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

  SERVICE_NAME=$(echo "$SERVICE_NAME" | xargs)
  EXISTING_CUSTOMER_NAME=$(echo "$EXISTING_CUSTOMER_NAME" | xargs)

  echo -e "\nWhat time would you like your $SERVICE_NAME, $EXISTING_CUSTOMER_NAME?"
  read SERVICE_TIME

  SERVICE_TIME=$(echo "$SERVICE_TIME" | xargs)

  INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $EXISTING_CUSTOMER_NAME."

}

MAIN

