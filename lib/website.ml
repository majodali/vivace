(** The Website domain: pages written, reviewed and published on a site that is
    designed, hosted and launched. *)

let name = "website"
let summary = "building and launching a website: pages, design, hosting"

let kinds =
  Domain.
    [
      { singular = "page"; plural = "pages" };
      { singular = "person"; plural = "people" };
    ]

type fact =
  | Brief_agreed
  | Design_approved
  | Domain_registered
  | Hosting_ready
  | Template_built
  | Site_live
  | Analytics_installed
  | Accessibility_passed
  | Drafted of string
  | Reviewed of string * string
  | Built of string
  | Published of string
  | In_navigation of string

let one f = function [ a ] -> f a | _ -> invalid_arg "one"
let two f = function [ a; b ] -> f a b | _ -> invalid_arg "two"
let none f = function [] -> f | _ -> invalid_arg "none"

let nullary yes no fact : fact Domain.form =
  {
    yes;
    no;
    make = none fact;
    args = (fun f -> if f = fact then Some [] else None);
  }

let forms : fact Domain.form list =
  [
    nullary "the brief is agreed" "the brief is not agreed" Brief_agreed;
    nullary "the design is approved" "the design is not approved"
      Design_approved;
    nullary "the domain name is registered" "the domain name is not registered"
      Domain_registered;
    nullary "hosting is set up" "hosting is not set up" Hosting_ready;
    nullary "the page template is built" "the page template is not built"
      Template_built;
    nullary "the site is live" "the site is not live" Site_live;
    nullary "analytics is installed" "analytics is not installed"
      Analytics_installed;
    nullary "the site passes the accessibility check"
      "the site fails the accessibility check" Accessibility_passed;
    {
      yes = "the text of {page} is drafted";
      no = "the text of {page} is not drafted";
      make = one (fun p -> Drafted p);
      args = (function Drafted p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{person} has reviewed {page}";
      no = "{person} has not reviewed {page}";
      make = two (fun who p -> Reviewed (who, p));
      args = (function Reviewed (who, p) -> Some [ who; p ] | _ -> None);
    };
    {
      yes = "{page} is built";
      no = "{page} is not built";
      make = one (fun p -> Built p);
      args = (function Built p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{page} is published";
      no = "{page} is not published";
      make = one (fun p -> Published p);
      args = (function Published p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{page} is in the navigation";
      no = "{page} is not in the navigation";
      make = one (fun p -> In_navigation p);
      args = (function In_navigation p -> Some [ p ] | _ -> None);
    };
  ]
