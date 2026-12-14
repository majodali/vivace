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

let nullary yes no about fact : fact Domain.form =
  {
    yes;
    no;
    about;
    make = none fact;
    args = (fun f -> if f = fact then Some [] else None);
  }

let forms : fact Domain.form list =
  [
    nullary "the brief is agreed" "the brief is not agreed"
      "The client and the builder agree what the site is for and what it holds."
      Brief_agreed;
    nullary "the design is approved" "the design is not approved"
      "The client has accepted how the site will look." Design_approved;
    nullary "the domain name is registered" "the domain name is not registered"
      "The site's address is owned and can be pointed at a host."
      Domain_registered;
    nullary "hosting is set up" "hosting is not set up"
      "There is a host able to serve the site's pages." Hosting_ready;
    nullary "the page template is built" "the page template is not built"
      "The approved design exists as a working page template." Template_built;
    nullary "the site is live" "the site is not live"
      "Visitors who type the site's address get the site." Site_live;
    nullary "analytics is installed" "analytics is not installed"
      "Visits to the site are being counted." Analytics_installed;
    nullary "the site passes the accessibility check"
      "the site fails the accessibility check"
      "An accessibility checker finds no failures on the published pages."
      Accessibility_passed;
    {
      yes = "the text of {page} is drafted";
      no = "the text of {page} is not drafted";
      about = "A full first version of the page's words exists.";
      make = one (fun p -> Drafted p);
      args = (function Drafted p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{person} has reviewed {page}";
      no = "{person} has not reviewed {page}";
      about = "The person has read the page and accepts it.";
      make = two (fun who p -> Reviewed (who, p));
      args = (function Reviewed (who, p) -> Some [ who; p ] | _ -> None);
    };
    {
      yes = "{page} is built";
      no = "{page} is not built";
      about =
        "The page exists in the site's template, with its text, and can be \
         previewed.";
      make = one (fun p -> Built p);
      args = (function Built p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{page} is published";
      no = "{page} is not published";
      about = "The page is on the host and can be reached by its address.";
      make = one (fun p -> Published p);
      args = (function Published p -> Some [ p ] | _ -> None);
    };
    {
      yes = "{page} is in the navigation";
      no = "{page} is not in the navigation";
      about = "The site's menu links to the page.";
      make = one (fun p -> In_navigation p);
      args = (function In_navigation p -> Some [ p ] | _ -> None);
    };
  ]
