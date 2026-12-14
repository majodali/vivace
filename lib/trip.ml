(** The Trip domain: travellers going to places by journeys, staying in stays.
*)

let name = "trip"
let summary = "people travelling: documents, journeys, places to stay"

let kinds =
  Domain.
    [
      { singular = "traveller"; plural = "travellers" };
      { singular = "place"; plural = "places" };
      { singular = "journey"; plural = "journeys" };
      { singular = "stay"; plural = "stays" };
    ]

type fact =
  | Dates_agreed
  | Itinerary_agreed
  | Has_passport of string
  | Has_visa of string * string
  | Has_leave of string
  | Has_insurance of string
  | Journey_booked of string
  | Journey_paid of string
  | Stay_booked of string
  | Stay_paid of string
  | Packed of string
  | Arrived of string * string

let one f = function [ a ] -> f a | _ -> invalid_arg "one"
let two f = function [ a; b ] -> f a b | _ -> invalid_arg "two"
let none f = function [] -> f | _ -> invalid_arg "none"

let forms : fact Domain.form list =
  [
    {
      yes = "the dates are agreed";
      no = "the dates are not agreed";
      about =
        "The travellers have settled when they leave and when they return.";
      make = none Dates_agreed;
      args = (function Dates_agreed -> Some [] | _ -> None);
    };
    {
      yes = "the itinerary is agreed";
      no = "the itinerary is not agreed";
      about = "What they will do, day by day, is settled.";
      make = none Itinerary_agreed;
      args = (function Itinerary_agreed -> Some [] | _ -> None);
    };
    {
      yes = "{traveller} has a valid passport";
      no = "{traveller} has no valid passport";
      about = "The traveller holds a passport valid for the whole trip.";
      make = one (fun t -> Has_passport t);
      args = (function Has_passport t -> Some [ t ] | _ -> None);
    };
    {
      yes = "{traveller} has a visa for {place}";
      no = "{traveller} has no visa for {place}";
      about = "The traveller holds the visa that the place requires.";
      make = two (fun t p -> Has_visa (t, p));
      args = (function Has_visa (t, p) -> Some [ t; p ] | _ -> None);
    };
    {
      yes = "{traveller} has leave from work";
      no = "{traveller} has no leave from work";
      about = "The traveller's employer has approved the time off.";
      make = one (fun t -> Has_leave t);
      args = (function Has_leave t -> Some [ t ] | _ -> None);
    };
    {
      yes = "{traveller} has travel insurance";
      no = "{traveller} has no travel insurance";
      about = "An insurance policy covers the traveller for the trip.";
      make = one (fun t -> Has_insurance t);
      args = (function Has_insurance t -> Some [ t ] | _ -> None);
    };
    {
      yes = "{journey} is booked";
      no = "{journey} is not booked";
      about = "Seats are reserved on the journey. They may not be paid for yet.";
      make = one (fun j -> Journey_booked j);
      args = (function Journey_booked j -> Some [ j ] | _ -> None);
    };
    {
      yes = "{journey} is paid for";
      no = "{journey} is not paid for";
      about = "The journey's fare is paid in full.";
      make = one (fun j -> Journey_paid j);
      args = (function Journey_paid j -> Some [ j ] | _ -> None);
    };
    {
      yes = "{stay} is reserved";
      no = "{stay} is not reserved";
      about = "The stay is holding a room. It may not be paid for yet.";
      make = one (fun s -> Stay_booked s);
      args = (function Stay_booked s -> Some [ s ] | _ -> None);
    };
    {
      yes = "{stay} is paid for";
      no = "{stay} is not paid for";
      about = "The stay's bill is paid in full.";
      make = one (fun s -> Stay_paid s);
      args = (function Stay_paid s -> Some [ s ] | _ -> None);
    };
    {
      yes = "{traveller} has packed";
      no = "{traveller} has not packed";
      about = "The traveller's bags are ready to go.";
      make = one (fun t -> Packed t);
      args = (function Packed t -> Some [ t ] | _ -> None);
    };
    {
      yes = "{traveller} has arrived in {place}";
      no = "{traveller} has not arrived in {place}";
      about = "The traveller is physically at the place.";
      make = two (fun t p -> Arrived (t, p));
      args = (function Arrived (t, p) -> Some [ t; p ] | _ -> None);
    };
  ]
